// lib/shared/data/local/migrations/v1_initial_schema.dart

import 'package:sqflite/sqflite.dart';

import 'migration.dart';

final class V1InitialSchema implements Migration {
  const V1InitialSchema();

  @override
  int get version => 1;

  @override
  Future<void> up(Database db) async {
    final batch = db.batch();

    // ── users ──────────────────────────────────────────────────
    batch.execute('''
      CREATE TABLE users (
        id            TEXT    PRIMARY KEY,
        provider_id   TEXT    NOT NULL,
        provider      TEXT    NOT NULL DEFAULT 'google',
        created_at    INTEGER NOT NULL,
        last_seen_at  INTEGER NOT NULL,
        deleted_at    INTEGER
      )
    ''');

    batch.execute('''
      CREATE UNIQUE INDEX idx_users_provider
        ON users(provider_id, provider)
    ''');

    // ── profiles ───────────────────────────────────────────────
    batch.execute('''
      CREATE TABLE profiles (
        id            TEXT    PRIMARY KEY,
        user_id       TEXT    NOT NULL UNIQUE,
        display_name  TEXT    NOT NULL,
        avatar_url    TEXT,
        total_hexes   INTEGER NOT NULL DEFAULT 0,
        total_km      REAL    NOT NULL DEFAULT 0.0,
        created_at    INTEGER NOT NULL,
        updated_at    INTEGER NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    // ── visited_hexes ──────────────────────────────────────────
    batch.execute('''
      CREATE TABLE visited_hexes (
        h3_index         TEXT    NOT NULL,
        user_id          TEXT    NOT NULL,
        first_visited_at INTEGER NOT NULL,
        visit_count      INTEGER NOT NULL DEFAULT 1,
        last_visited_at  INTEGER NOT NULL,
        synced           INTEGER NOT NULL DEFAULT 0,
        PRIMARY KEY (h3_index, user_id),
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    batch.execute('''
      CREATE INDEX idx_vh_user_id
        ON visited_hexes(user_id)
    ''');

    batch.execute('''
      CREATE INDEX idx_vh_synced
        ON visited_hexes(synced, user_id)
        WHERE synced = 0
    ''');

    // ── journal_entries ────────────────────────────────────────
    batch.execute('''
      CREATE TABLE journal_entries (
        id          TEXT    PRIMARY KEY,
        user_id     TEXT    NOT NULL,
        h3_index    TEXT,
        title       TEXT    NOT NULL DEFAULT "",
        body        TEXT    NOT NULL DEFAULT "",
        mood        TEXT,
        photo_urls  TEXT    NOT NULL DEFAULT "[]",
        created_at  INTEGER NOT NULL,
        updated_at  INTEGER NOT NULL,
        deleted_at  INTEGER,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    batch.execute('''
      CREATE INDEX idx_je_user_id_created
        ON journal_entries(user_id, created_at DESC)
        WHERE deleted_at IS NULL
    ''');

    batch.execute('''
      CREATE INDEX idx_je_h3_index
        ON journal_entries(h3_index)
        WHERE h3_index IS NOT NULL AND deleted_at IS NULL
    ''');

    // ── achievements ───────────────────────────────────────────
    batch.execute('''
      CREATE TABLE achievements (
        id          TEXT    PRIMARY KEY,
        key         TEXT    NOT NULL UNIQUE,
        name        TEXT    NOT NULL,
        description TEXT    NOT NULL,
        category    TEXT    NOT NULL,
        icon        TEXT    NOT NULL,
        sort_order  INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // ── user_achievements ──────────────────────────────────────
    batch.execute('''
      CREATE TABLE user_achievements (
        id             TEXT    PRIMARY KEY,
        user_id        TEXT    NOT NULL,
        achievement_id TEXT    NOT NULL,
        unlocked_at    INTEGER,
        progress       INTEGER NOT NULL DEFAULT 0,
        target         INTEGER NOT NULL DEFAULT 1,
        UNIQUE (user_id, achievement_id),
        FOREIGN KEY (user_id)        REFERENCES users(id)        ON DELETE CASCADE,
        FOREIGN KEY (achievement_id) REFERENCES achievements(id) ON DELETE CASCADE
      )
    ''');

    batch.execute('''
      CREATE INDEX idx_ua_user_id
        ON user_achievements(user_id)
    ''');

    batch.execute('''
      CREATE INDEX idx_ua_unlocked
        ON user_achievements(user_id, unlocked_at)
        WHERE unlocked_at IS NOT NULL
    ''');

    // ── groups ─────────────────────────────────────────────────
    batch.execute('''
      CREATE TABLE groups (
        id           TEXT    PRIMARY KEY,
        owner_id     TEXT    NOT NULL,
        name         TEXT    NOT NULL,
        description  TEXT    NOT NULL DEFAULT "",
        invite_code  TEXT    NOT NULL UNIQUE,
        created_at   INTEGER NOT NULL,
        updated_at   INTEGER NOT NULL,
        FOREIGN KEY (owner_id) REFERENCES users(id) ON DELETE RESTRICT
      )
    ''');

    batch.execute('''
      CREATE UNIQUE INDEX idx_groups_invite_code
        ON groups(invite_code)
    ''');

    // ── group_members ──────────────────────────────────────────
    batch.execute('''
      CREATE TABLE group_members (
        id        TEXT    PRIMARY KEY,
        group_id  TEXT    NOT NULL,
        user_id   TEXT    NOT NULL,
        role      TEXT    NOT NULL DEFAULT "member",
        joined_at INTEGER NOT NULL,
        UNIQUE (group_id, user_id),
        FOREIGN KEY (group_id) REFERENCES groups(id) ON DELETE CASCADE,
        FOREIGN KEY (user_id)  REFERENCES users(id)  ON DELETE CASCADE
      )
    ''');

    batch.execute('CREATE INDEX idx_gm_group_id ON group_members(group_id)');
    batch.execute('CREATE INDEX idx_gm_user_id  ON group_members(user_id)');

    // ── settings ───────────────────────────────────────────────
    batch.execute('''
      CREATE TABLE settings (
        user_id             TEXT    PRIMARY KEY,
        map_style           INTEGER NOT NULL DEFAULT 0,
        tracking_mode       INTEGER NOT NULL DEFAULT 1,
        hex_resolution      INTEGER NOT NULL DEFAULT 9,
        offline_radius_km   INTEGER NOT NULL DEFAULT 5,
        show_others_hexes   INTEGER NOT NULL DEFAULT 1,
        backup_enabled      INTEGER NOT NULL DEFAULT 0,
        updated_at          INTEGER NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    // ── seed: achievement catalogue ────────────────────────────
    final now = DateTime.now().millisecondsSinceEpoch;

    batch.execute('''
      INSERT INTO achievements (id, key, name, description, category, icon, sort_order)
      VALUES
        ("ach_001", "first_hex",       "First step",         "Reveal your first hex tile",             "exploration", "explore",         1),
        ("ach_002", "hex_100",         "Century",            "Reveal 100 hex tiles",                   "exploration", "map",             2),
        ("ach_003", "hex_1000",        "Cartographer",       "Reveal 1000 hex tiles",                  "exploration", "globe",           3),
        ("ach_004", "first_journal",   "Memory keeper",      "Write your first journal entry",         "journal",     "book",            4),
        ("ach_005", "journal_10",      "Storyteller",        "Write 10 journal entries",               "journal",     "pencil",          5),
        ("ach_006", "first_group",     "Trailblazers",       "Join or create a group",                 "social",      "users",           6),
        ("ach_007", "streak_7",        "Week warrior",       "Explore on 7 consecutive days",          "streak",      "flame",           7),
        ("ach_008", "streak_30",       "Monthly explorer",   "Explore on 30 consecutive days",         "streak",      "calendar",        8)
    ''');

    await batch.commit(noResult: true);
  }
}