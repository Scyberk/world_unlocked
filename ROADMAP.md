# World Unlocked — Development Roadmap

**Version:** 1.4 (updated through Phase 4)
**Last updated:** Phase 4 — Database Layer

---

## Status Legend

| Symbol | Meaning |
|--------|---------|
| ✅ | Complete |
| 🔄 | In progress |
| ⬜ | Not started |
| 🔒 | Blocked by dependency |

---

## Milestone 1 — Foundation
*All infrastructure required before any gameplay feature can be built.*

| Phase | Title | Status | Key deliverables |
|-------|-------|--------|-----------------|
| 1 | Project structure | ✅ | Folder tree, `pubspec.yaml`, Clean Architecture layout |
| 2 | Navigation | ✅ | GoRouter, auth guard, `BottomNavShell`, 8 screen placeholders |
| 3 | Database schema | ✅ | ERD, DDL for 9 tables, index strategy, Supabase alignment |
| 4 | Database layer | ✅ | `DatabaseHelper`, migrations, `Result<T>`, models, datasources, repositories, Riverpod providers |

**Milestone 1 complete.** All infrastructure is in place. No gameplay features exist yet.

---

## Milestone 2 — Core Gameplay Loop
*The minimum set of features that makes the app worth opening.*

| Phase | Title | Status | Key deliverables | Depends on |
|-------|-------|--------|-----------------|------------|
| 5 | GPS & exploration service | ⬜ | `geolocator` stream, background tracking, `ExploreSession`, `GpsDatasource` | Phase 4 |
| 6 | H3 tile engine | ⬜ | `RevealTilesInRadius`, ring queries, resolution handling, first-install reveal | Phase 5 |
| 7 | Map presentation | ⬜ | `flutter_map` integration, fog overlay, hex tile layer, map controls | Phase 6 |

**Milestone 2 exit criteria:** User can open the app, see a map, move around, and watch fog lift in real time. Hexes persist across restarts.

---

## Milestone 3 — Identity & Persistence
*Users have accounts, data is tied to an identity, and stats are meaningful.*

| Phase | Title | Status | Key deliverables | Depends on |
|-------|-------|--------|-----------------|------------|
| 8 | Auth — Google Sign-In | ⬜ | `GoogleSignIn` integration, `User` creation, `Profile` init, real `AuthNotifier` | Phase 4 |
| 9 | Profile & Settings | ⬜ | Profile screen, stats display, settings UI, persistence via SQLite | Phase 8 |

**Milestone 3 exit criteria:** User can sign in with Google, see their hex count and km explored, and change app settings.

---

## Milestone 4 — Rich Features
*Journal, social, and achievement systems that give long-term engagement.*

| Phase | Title | Status | Key deliverables | Depends on |
|-------|-------|--------|-----------------|------------|
| 10 | Journal UI | ⬜ | Entry list, entry editor, mood picker, photo attachment, map-tap integration | Phase 7, 8 |
| 11 | Groups UI | ⬜ | Group creation, invite code flow, member list, group hex overlay | Phase 8 |
| 11 | Achievements UI | ⬜ | Achievement catalogue, progress bars, unlock animation | Phase 6, 8 |

**Milestone 4 exit criteria:** Users can write journal entries, join groups, and earn badges.

---

## Milestone 5 — Cloud & Polish
*Optional cloud backup and production-readiness.*

| Phase | Title | Status | Key deliverables | Depends on |
|-------|-------|--------|-----------------|------------|
| 12 | Supabase sync | ⬜ | Supabase client init, RLS policies, incremental hex push, sync status UI | Phase 8 |

**Milestone 5 exit criteria:** Users who enable backup can restore their exploration data on a new device.

---

## Detailed Phase Specifications

### ✅ Phase 1 — Project Structure
**Goal:** Establish the complete folder architecture before writing any logic.

**Delivered:**
- Feature-first Clean Architecture folder tree
- `pubspec.yaml` with all required dependencies
- Riverpod, GoRouter, sqflite, flutter_map, h3_flutter, geolocator, google_sign_in, supabase_flutter
- Architecture documentation

---

### ✅ Phase 2 — Navigation
**Goal:** Working navigation skeleton with auth-state-driven routing.

**Delivered:**
- `go_router ^13.2.0` added to pubspec
- `RouteNames` / `RoutePaths` constants
- `AuthNotifier` stub (real implementation in Phase 8)
- `GoRouter` with `ShellRoute`, redirect guard, `_AuthNotifierListenable` bridge
- `BottomNavShell` with `NavigationBar` (5 tabs)
- `AppTheme` (light + dark, Material 3, forest green seed)
- 8 placeholder screens: Splash, Login, Map, Journal, Group, Achievement, Profile, Settings

---

### ✅ Phase 3 — Database Schema
**Goal:** Design and document the complete relational schema before writing any code.

**Delivered:**
- ERD covering all 9 tables with cardinality
- Full DDL for: `users`, `profiles`, `visited_hexes`, `journal_entries`, `achievements`, `user_achievements`, `groups`, `group_members`, `settings`
- Index strategy with rationale for each index
- Supabase (PostgreSQL) alignment notes
- H3 resolution scalability design

---

### ✅ Phase 4 — Database Layer
**Goal:** Implement the full database layer — no UI code.

**Delivered:**
- `failures.dart` — sealed `Failure` hierarchy (Database, NotFound, Validation, Network, Unknown)
- `result.dart` — `Result<T>` sealed union with `fold`, `valueOrThrow`
- `migration.dart` — `Migration` abstract interface
- `v1_initial_schema.dart` — complete schema DDL in a single batched migration, with 8 seeded achievements
- `DatabaseHelper` — singleton, WAL mode, FK enforcement, migration runner, transaction helpers
- **Map feature:** `HexTile` entity, `HexTileModel`, `HexRepository` interface, `HexLocalDatasource`, `HexRepositoryImpl`
- **Journal feature:** `JournalEntry`, `JournalEntryModel`, `JournalRepository`, `JournalLocalDatasource`, `JournalRepositoryImpl`
- **Achievement feature:** `Achievement` + `UserAchievement`, models, repository, datasource, impl
- **Group feature:** `Group` + `GroupMember`, models, repository, datasource, impl
- `database_providers.dart` — all Riverpod providers for DB, datasources, and repositories

---

### ⬜ Phase 5 — GPS & Exploration Service
**Goal:** Integrate `geolocator`, implement background tracking, model an exploration session.

**Planned deliverables:**
- `GpsDatasource` — wraps `geolocator` position stream
- `ExploreSession` entity + model
- `ExplorationRepository` interface + impl
- `ExplorationNotifier` (Riverpod) — start/stop/process GPS updates
- Permission handling (iOS + Android manifests)

---

### ⬜ Phase 6 — H3 Tile Engine
**Goal:** Convert GPS positions to H3 tiles, compute reveal rings, handle first-install reveal.

**Planned deliverables:**
- `H3Index` value object
- `RevealTilesInRadius` use case
- First-install 1 km radius seeding
- Resolution-change re-binning logic
- `GetRevealedTiles` use case

---

### ⬜ Phase 7 — Map Presentation
**Goal:** Render a real interactive map with live fog of war.

**Planned deliverables:**
- `flutter_map` `TileLayer` with OpenStreetMap
- `FogOverlay` — custom layer drawing filled H3 polygons over unrevealed tiles
- `HexTileLayer` — renders revealed tiles
- `MapController` integration (centre on user, zoom)
- `MapScreen` full implementation replacing placeholder

---

### ⬜ Phase 8 — Auth (Google Sign-In)
**Goal:** Replace the stub `AuthNotifier` with real Google Sign-In. Create user + profile on first sign-in.

**Planned deliverables:**
- `AuthDatasource` — `GoogleSignIn` integration
- `AuthRepositoryImpl`
- `SignInWithGoogle` + `SignOut` use cases
- User + profile creation in a single SQLite transaction
- `AuthNotifier` — real implementation with session restoration

---

### ⬜ Phase 9 — Profile & Settings
**Goal:** Build profile and settings screens backed by live data.

**Planned deliverables:**
- `ProfileScreen` — display name, avatar, total hexes, total km, join date
- `SettingsScreen` — map style, tracking mode, hex resolution, backup toggle
- `SettingsDatasource` + repository
- `ProfileNotifier` + `SettingsNotifier`

---

### ⬜ Phase 10 — Journal UI
**Goal:** Full journal feature backed by Phase 4 database layer.

**Planned deliverables:**
- `JournalScreen` — chronological entry list
- Journal entry editor — title, body, mood picker, photo attachment
- Map tap integration — open journal for a specific hex
- `JournalNotifier`

---

### ⬜ Phase 11 — Groups & Achievements UI
**Goal:** Social and achievement features.

**Planned deliverables:**
- `GroupScreen` — group list, create group, invite code input, member list
- Group hex overlay on map
- `AchievementScreen` — full catalogue, progress bars, unlock animation
- Achievement unlock triggers wired to gameplay events

---

### ⬜ Phase 12 — Supabase Sync
**Goal:** Optional cloud backup of explored hexes.

**Planned deliverables:**
- `SupabaseClient` wrapper initialisation
- `TileRemoteDatasource` — batch upsert to Supabase
- Incremental sync worker (push `synced = 0` rows, mark `synced = 1` on success)
- RLS policy setup documentation
- Sync status indicator in Settings

---

## Cross-Cutting Concerns (all phases)

| Concern | Approach |
|---------|---------|
| Error handling | `Result<T>` — no exceptions in presentation layer |
| Null safety | Dart 3 sound null safety throughout |
| Testing | Unit tests alongside each phase; integration tests for DB layer |
| Permissions | GPS permissions handled in Phase 5; manifest updates documented |
| Dark mode | `ThemeMode.system` from Phase 2; all widgets must support both modes |
| Accessibility | Semantic labels on interactive elements; minimum 44×44 px tap targets |
