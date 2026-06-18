# World Unlocked — Product Requirements Document

**Version:** 1.4 (updated through Phase 4)
**Last updated:** Phase 4 — Database Layer
**Status:** In development

---

## 1. Product Overview

World Unlocked is a mobile exploration game for iOS and Android. The world starts completely covered in fog. When a user installs the app, a 1 km radius around their installation location is revealed. As they travel through the real world, nearby territory becomes permanently revealed on their personal map. The core loop is simple: go outside, reveal the world.

### 1.1 Vision

Turn everyday movement into a game of discovery. Every commute, walk, and trip leaves a permanent mark on the player's map — a growing record of everywhere they have ever been.

### 1.2 Target Users

- Casual walkers and commuters who want a passive reason to explore
- Runners and cyclists tracking territory coverage
- Travellers who want a visual record of places visited
- Groups of friends exploring a city together

---

## 2. Core Features

### 2.1 Fog of War Map (P0)

- The map is fully obscured on first install
- A 1 km radius is revealed at the installation location
- GPS movement continuously reveals new territory
- Revealed territory is permanent — it never re-fogsw
- Territory is stored as H3 hexagonal tiles (default resolution 9)
- The map uses OpenStreetMap tiles via `flutter_map`

### 2.2 Exploration Tracking (P0)

- Background GPS tracking records the user's path
- Hexes within a configurable radius of the user's position are revealed
- Exploration sessions record distance travelled and tiles revealed
- The app works fully offline — no internet required to explore

### 2.3 Journal (P1)

- Users can write freeform journal entries anchored to a hex tile
- Entries support a title, body text, mood tag, and photo attachments
- Entries are soft-deleted (recoverable)
- The journal is browsable chronologically and via map tap

### 2.4 Achievements (P1)

- A static catalogue of achievements (e.g. "First step", "Century", "Cartographer")
- Achievements are unlocked automatically as gameplay milestones are reached
- Progress toward unearned achievements is tracked and displayed
- Categories: exploration, journal, social, streak

### 2.5 Groups (P1)

- Users can create or join groups via a short invite code
- Group members' revealed hexes are optionally shown on the user's map
- Roles: owner, admin, member
- Group data is stored locally and optionally synced to cloud

### 2.6 Profile & Stats (P1)

- Each user has a display name and avatar
- Profile shows total hexes revealed and total kilometres explored
- Stats are updated via denormalized write-through counters

### 2.7 Settings (P2)

- Map style: standard, satellite, terrain
- Tracking mode: manual, auto, high-accuracy
- H3 resolution: configurable per user (7–11)
- Offline radius: how far ahead to cache map tiles
- Show others' hexes: toggle group hex visibility
- Backup: enable/disable Supabase cloud sync

### 2.8 Cloud Backup via Supabase (P2 — optional)

- Explored hex tiles are pushed to Supabase when online
- Sync is incremental — only unsynced rows are pushed
- Row Level Security ensures users only access their own data
- The app is fully functional without ever enabling backup

---

## 3. Non-Functional Requirements

### 3.1 Offline-first

All core gameplay must function with no network connection. SQLite is the source of truth. Supabase is a backup, not a dependency.

### 3.2 Performance

- Map rendering must not block the UI thread
- Hex tile queries must complete in < 50 ms for users with up to 50 000 tiles
- GPS updates must be processed without perceptible lag

### 3.3 Battery

- Background tracking must use the lowest acceptable GPS accuracy for the current tracking mode
- High-accuracy mode is opt-in only

### 3.4 Privacy

- Location data never leaves the device unless the user explicitly enables cloud backup
- No analytics or advertising SDKs

### 3.5 Platform Support

- iOS 14+
- Android 6.0+ (API 23+)
- Flutter 3.x / Dart 3.x

---

## 4. Out of Scope (v1.0)

- Web or desktop versions
- Real-time multiplayer (group hexes are read-only views, not live)
- In-app purchases or monetisation
- Social feeds or public profiles
- Leaderboards

---

## 5. Screen Inventory

| Screen | Route | Status |
|--------|-------|--------|
| Splash | `/splash` | ✓ Phase 2 |
| Login | `/login` | ✓ Phase 2 (stub) |
| Map | `/map` | ✓ Phase 2 (placeholder) |
| Journal | `/journal` | ✓ Phase 2 (placeholder) |
| Group | `/group` | ✓ Phase 2 (placeholder) |
| Achievement | `/achievement` | ✓ Phase 2 (placeholder) |
| Profile | `/profile` | ✓ Phase 2 (placeholder) |
| Settings | `/settings` | ✓ Phase 2 (placeholder) |

---

## 6. Phase Completion Summary

| Phase | Scope | Status |
|-------|-------|--------|
| 1 | Project structure, folder architecture, dependencies | ✓ Complete |
| 2 | Navigation, routing, screen placeholders, auth guard | ✓ Complete |
| 3 | Database schema design (ERD, DDL, indexes) | ✓ Complete |
| 4 | Database layer implementation (migrations, models, repositories) | ✓ Complete |
| 5 | GPS & exploration service | Pending |
| 6 | H3 tile engine | Pending |
| 7 | Map presentation (flutter_map + fog overlay) | Pending |
| 8 | Auth feature (real Google Sign-In) | Pending |
| 9 | Profile + Settings | Pending |
| 10 | Journal feature UI | Pending |
| 11 | Group + Achievement UI | Pending |
| 12 | Supabase sync | Pending |
