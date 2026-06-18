# World Unlocked — Database Reference

**Version:** 1.4 (updated through Phase 4)
**Last updated:** Phase 4 — Database Layer
**Engine:** SQLite via `sqflite ^2.3.2`
**Current schema version:** 1

---

## 1. Overview

World Unlocked uses SQLite as its primary (and only required) data store. The database is opened as a singleton via `DatabaseHelper.instance`. Supabase (PostgreSQL) is an optional cloud mirror — it is never required for the app to function.

**PRAGMA settings applied on every open:**
```sql
PRAGMA foreign_keys = ON;
PRAGMA journal_mode = WAL;
```

---

## 2. Entity Relationship Diagram

```
USERS ──────────────── PROFILES          (1:1)
USERS ──────────────── VISITED_HEXES     (1:many)
USERS ──────────────── JOURNAL_ENTRIES   (1:many)
VISITED_HEXES ──────── JOURNAL_ENTRIES   (1:many, nullable anchor)
USERS ──────────────── USER_ACHIEVEMENTS (1:many)
ACHIEVEMENTS ────────── USER_ACHIEVEMENTS (1:many)
USERS ──────────────── GROUPS (owner)    (1:many)
GROUPS ─────────────── GROUP_MEMBERS     (1:many)
USERS ──────────────── GROUP_MEMBERS     (1:many)
USERS ──────────────── SETTINGS          (1:1)
```

---

## 3. Table Definitions

### `users`
Root identity record. Contains only auth-layer data. All display data is in `profiles`.

```sql
CREATE TABLE users (
  id            TEXT    PRIMARY KEY,       -- UUID v4, client-generated
  provider_id   TEXT    NOT NULL,          -- opaque ID from auth provider
  provider      TEXT    NOT NULL DEFAULT 'google',
  created_at    INTEGER NOT NULL,          -- Unix ms
  last_seen_at  INTEGER NOT NULL,
  deleted_at    INTEGER,                   -- soft delete; NULL = active

  UNIQUE (provider_id, provider)
);
```

**Design note:** `id` is a client UUID, decoupled from any auth provider. Supports adding Apple or email auth without schema changes.

---

### `profiles`
All user-facing display data, separated from `users` for clean querying.

```sql
CREATE TABLE profiles (
  id            TEXT    PRIMARY KEY,       -- same UUID as users.id (1:1)
  user_id       TEXT    NOT NULL UNIQUE,
  display_name  TEXT    NOT NULL,
  avatar_url    TEXT,
  total_hexes   INTEGER NOT NULL DEFAULT 0,  -- denormalized write-through counter
  total_km      REAL    NOT NULL DEFAULT 0.0, -- denormalized write-through counter
  created_at    INTEGER NOT NULL,
  updated_at    INTEGER NOT NULL,

  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);
```

**Design note:** `total_hexes` and `total_km` are denormalized for O(1) profile reads. Updated transactionally whenever a hex is inserted.

---

### `visited_hexes`
Core gameplay table. One row per user per H3 hex cell ever visited.

```sql
CREATE TABLE visited_hexes (
  h3_index         TEXT    NOT NULL,       -- H3 cell index string
  user_id          TEXT    NOT NULL,
  first_visited_at INTEGER NOT NULL,       -- Unix ms
  visit_count      INTEGER NOT NULL DEFAULT 1,
  last_visited_at  INTEGER NOT NULL,
  synced           INTEGER NOT NULL DEFAULT 0, -- 0=local-only, 1=synced

  PRIMARY KEY (h3_index, user_id),         -- composite PK: one row per user per hex

  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);
```

**Upsert behaviour:** `INSERT ... ON CONFLICT DO UPDATE SET visit_count = visit_count + 1`. Revisits increment the counter and reset `synced = 0` (triggering re-sync).

---

### `journal_entries`
Freeform entries optionally anchored to an H3 hex.

```sql
CREATE TABLE journal_entries (
  id          TEXT    PRIMARY KEY,         -- UUID v4
  user_id     TEXT    NOT NULL,
  h3_index    TEXT,                        -- nullable location anchor
  title       TEXT    NOT NULL DEFAULT "",
  body        TEXT    NOT NULL DEFAULT "",
  mood        TEXT,                        -- 'happy' | 'tired' | 'awed' | etc.
  photo_urls  TEXT    NOT NULL DEFAULT "[]", -- JSON array of local/remote paths
  created_at  INTEGER NOT NULL,
  updated_at  INTEGER NOT NULL,
  deleted_at  INTEGER,                     -- soft delete

  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);
```

**Design note:** `photo_urls` is a JSON array — photos are always read as a unit, normalising into a separate table would only add joins.

---

### `achievements`
Static catalogue — populated at migration time, not at runtime.

```sql
CREATE TABLE achievements (
  id          TEXT    PRIMARY KEY,
  key         TEXT    NOT NULL UNIQUE,     -- machine key, e.g. 'first_hex'
  name        TEXT    NOT NULL,
  description TEXT    NOT NULL,
  category    TEXT    NOT NULL,            -- 'exploration' | 'social' | 'journal' | 'streak'
  icon        TEXT    NOT NULL,
  sort_order  INTEGER NOT NULL DEFAULT 0
);
```

**Seeded records (v1):**

| key | name | category |
|-----|------|----------|
| `first_hex` | First step | exploration |
| `hex_100` | Century | exploration |
| `hex_1000` | Cartographer | exploration |
| `first_journal` | Memory keeper | journal |
| `journal_10` | Storyteller | journal |
| `first_group` | Trailblazers | social |
| `streak_7` | Week warrior | streak |
| `streak_30` | Monthly explorer | streak |

---

### `user_achievements`
Records which users have unlocked which achievements and partial progress.

```sql
CREATE TABLE user_achievements (
  id             TEXT    PRIMARY KEY,
  user_id        TEXT    NOT NULL,
  achievement_id TEXT    NOT NULL,
  unlocked_at    INTEGER,                  -- NULL = in-progress
  progress       INTEGER NOT NULL DEFAULT 0,
  target         INTEGER NOT NULL DEFAULT 1,

  UNIQUE (user_id, achievement_id),

  FOREIGN KEY (user_id)        REFERENCES users(id)        ON DELETE CASCADE,
  FOREIGN KEY (achievement_id) REFERENCES achievements(id) ON DELETE CASCADE
);
```

---

### `groups`
Exploration groups. One owner; members join via a short invite code.

```sql
CREATE TABLE groups (
  id           TEXT    PRIMARY KEY,
  owner_id     TEXT    NOT NULL,
  name         TEXT    NOT NULL,
  description  TEXT    NOT NULL DEFAULT "",
  invite_code  TEXT    NOT NULL UNIQUE,
  created_at   INTEGER NOT NULL,
  updated_at   INTEGER NOT NULL,

  FOREIGN KEY (owner_id) REFERENCES users(id) ON DELETE RESTRICT
);
```

**Design note:** `ON DELETE RESTRICT` forces explicit group transfer or deletion before the owner account can be removed.

---

### `group_members`
Membership roster and role within a group.

```sql
CREATE TABLE group_members (
  id        TEXT    PRIMARY KEY,
  group_id  TEXT    NOT NULL,
  user_id   TEXT    NOT NULL,
  role      TEXT    NOT NULL DEFAULT "member", -- 'owner' | 'admin' | 'member'
  joined_at INTEGER NOT NULL,

  UNIQUE (group_id, user_id),

  FOREIGN KEY (group_id) REFERENCES groups(id) ON DELETE CASCADE,
  FOREIGN KEY (user_id)  REFERENCES users(id)  ON DELETE CASCADE
);
```

---

### `settings`
One row per user. `user_id` is the PK — no surrogate key needed for a 1:1 table.

```sql
CREATE TABLE settings (
  user_id             TEXT    PRIMARY KEY,
  map_style           INTEGER NOT NULL DEFAULT 0,   -- 0=standard, 1=satellite, 2=terrain
  tracking_mode       INTEGER NOT NULL DEFAULT 1,   -- 0=manual, 1=auto, 2=high-accuracy
  hex_resolution      INTEGER NOT NULL DEFAULT 9,   -- H3 resolution (7–11)
  offline_radius_km   INTEGER NOT NULL DEFAULT 5,
  show_others_hexes   INTEGER NOT NULL DEFAULT 1,   -- boolean
  backup_enabled      INTEGER NOT NULL DEFAULT 0,   -- boolean
  updated_at          INTEGER NOT NULL,

  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);
```

---

## 4. Index Strategy

```sql
-- visited_hexes: primary read — all hexes for a user (map load)
CREATE INDEX idx_vh_user_id
  ON visited_hexes(user_id);

-- visited_hexes: sync batch — only unsynced rows
CREATE INDEX idx_vh_synced
  ON visited_hexes(synced, user_id)
  WHERE synced = 0;                      -- partial index, stays small

-- journal_entries: list view, reverse chronological
CREATE INDEX idx_je_user_id_created
  ON journal_entries(user_id, created_at DESC)
  WHERE deleted_at IS NULL;

-- journal_entries: map tap — entries for a specific hex
CREATE INDEX idx_je_h3_index
  ON journal_entries(h3_index)
  WHERE h3_index IS NOT NULL AND deleted_at IS NULL;

-- user_achievements: all achievements for a user
CREATE INDEX idx_ua_user_id
  ON user_achievements(user_id);

-- user_achievements: earned-only view
CREATE INDEX idx_ua_unlocked
  ON user_achievements(user_id, unlocked_at)
  WHERE unlocked_at IS NOT NULL;

-- group_members: roster lookup + membership lookup
CREATE INDEX idx_gm_group_id ON group_members(group_id);
CREATE INDEX idx_gm_user_id  ON group_members(user_id);

-- groups: invite code lookup (join flow)
CREATE UNIQUE INDEX idx_groups_invite_code ON groups(invite_code);

-- users: provider lookup (sign-in flow)
CREATE UNIQUE INDEX idx_users_provider ON users(provider_id, provider);
```

**Rationale for partial indexes:** The `WHERE synced = 0` and `WHERE deleted_at IS NULL` partial indexes remain small regardless of total row count — they only index rows that still require action. For `visited_hexes` (potentially 50 000+ rows for active users), this is the difference between O(n) and O(log n) on sync batch queries.

---

## 5. Migration System

**Location:** `lib/shared/data/local/migrations/`

**Interface:**
```dart
abstract interface class Migration {
  int get version;
  Future<void> up(Database db);
}
```

**Rules:**
- Migrations are numbered sequentially starting at 1
- The list in `DatabaseHelper` is ordered and append-only — never remove or reorder
- `onCreate` runs all migrations from v1 to current
- `onUpgrade` runs only migrations with `version > oldVersion`
- Each migration runs in a single `db.batch()` for atomicity

**Current migrations:**

| Version | File | Description |
|---------|------|-------------|
| 1 | `v1_initial_schema.dart` | Full schema + achievement seed data |

**Adding a migration (future phases):**
1. Create `v2_<description>.dart` implementing `Migration`
2. Append it to the `_migrations` list in `DatabaseHelper`
3. Never edit `v1_initial_schema.dart`

---

## 6. Data Access Patterns

### Map screen load
```sql
SELECT * FROM visited_hexes WHERE user_id = ?;
-- Uses: idx_vh_user_id
```

### Reveal a new hex (upsert)
```sql
INSERT INTO visited_hexes (h3_index, user_id, first_visited_at, visit_count, last_visited_at, synced)
VALUES (?, ?, ?, 1, ?, 0)
ON CONFLICT(h3_index, user_id) DO UPDATE SET
  visit_count     = visit_count + 1,
  last_visited_at = excluded.last_visited_at,
  synced          = 0;
```

### Sync batch
```sql
SELECT * FROM visited_hexes WHERE synced = 0 AND user_id = ?;
-- Uses: idx_vh_synced (partial index)
```

### Journal list view
```sql
SELECT * FROM journal_entries
WHERE user_id = ? AND deleted_at IS NULL
ORDER BY created_at DESC;
-- Uses: idx_je_user_id_created
```

### Journal entries for a map hex
```sql
SELECT * FROM journal_entries
WHERE h3_index = ? AND user_id = ? AND deleted_at IS NULL
ORDER BY created_at DESC;
-- Uses: idx_je_h3_index
```

### Groups a user belongs to
```sql
SELECT g.* FROM groups g
JOIN group_members gm ON gm.group_id = g.id
WHERE gm.user_id = ?
ORDER BY g.created_at DESC;
-- Uses: idx_gm_user_id
```

### All hexes visible to a user (own + group members)
```sql
SELECT DISTINCT vh.h3_index
FROM visited_hexes vh
WHERE vh.user_id IN (
  SELECT gm2.user_id
  FROM group_members gm1
  JOIN group_members gm2 ON gm1.group_id = gm2.group_id
  WHERE gm1.user_id = :current_user_id
);
-- No schema change required — query-layer only
```

---

## 7. Supabase Alignment

The local SQLite schema is designed to mirror Supabase (PostgreSQL) exactly, with two additional Supabase-side columns for conflict resolution:

```sql
-- Supabase-only additions
ALTER TABLE visited_hexes ADD COLUMN updated_at TIMESTAMPTZ;
ALTER TABLE visited_hexes ADD COLUMN deleted_at TIMESTAMPTZ;
```

**Row Level Security (RLS) skeleton:**
```sql
ALTER TABLE visited_hexes ENABLE ROW LEVEL SECURITY;

CREATE POLICY "users see own hexes"
  ON visited_hexes FOR SELECT
  USING (auth.uid()::text = user_id);

CREATE POLICY "users insert own hexes"
  ON visited_hexes FOR INSERT
  WITH CHECK (auth.uid()::text = user_id);
```

**Sync protocol (Phase 12):**
1. Query `visited_hexes WHERE synced = 0 AND user_id = ?`
2. Batch upsert to Supabase
3. On success, `UPDATE visited_hexes SET synced = 1 WHERE h3_index IN (...)`

---

## 8. Dart Layer

### Result type
All repository methods return `Result<T>`:
```dart
sealed class Result<T> { ... }
final class Success<T> extends Result<T> { final T value; }
final class Failure<T> extends Result<T> { final core.Failure failure; }
```

### Failure hierarchy
```
Failure (sealed)
├── DatabaseFailure
├── NotFoundFailure
├── ValidationFailure
├── NetworkFailure
└── UnknownFailure
```

### Repository providers (Riverpod)
```dart
// lib/shared/data/local/database_providers.dart
final databaseHelperProvider        → DatabaseHelper
final hexLocalDatasourceProvider    → HexLocalDatasource
final journalLocalDatasourceProvider → JournalLocalDatasource
final achievementLocalDatasourceProvider → AchievementLocalDatasource
final groupLocalDatasourceProvider  → GroupLocalDatasource
final hexRepositoryProvider         → HexRepository
final journalRepositoryProvider     → JournalRepository
final achievementRepositoryProvider → AchievementRepository
final groupRepositoryProvider       → GroupRepository
```

---

## 9. H3 Resolution Reference

| Resolution | Avg hex area | Typical use |
|---|---|---|
| 7 | ~5.16 km² | City-scale overview |
| 8 | ~0.74 km² | Neighbourhood |
| **9 (default)** | **~0.11 km²** | **Street-level exploration** |
| 10 | ~0.015 km² | Fine-grained (high battery cost) |
| 11 | ~0.002 km² | Very fine (not recommended) |
