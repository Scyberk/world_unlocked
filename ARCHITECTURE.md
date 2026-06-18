# World Unlocked — Architecture Document

**Version:** 1.4 (updated through Phase 4)
**Last updated:** Phase 4 — Database Layer
**Status:** In development

---

## 1. Guiding Principles

1. **Offline-first.** SQLite is the source of truth. The app never requires network access for core gameplay.
2. **Clean Architecture.** Every feature has three layers: domain (pure Dart), data (I/O), and presentation (Flutter). Layers depend inward only.
3. **Feature-first folders.** Code is organised by feature, not by layer. Each feature is a self-contained vertical slice.
4. **Unidirectional data flow.** Widget → Riverpod provider → use case → repository → datasource. No layer skips.
5. **No magic strings.** Route names, table names, and column names are constants defined once and referenced everywhere.

---

## 2. Layer Diagram

```
┌─────────────────────────────────────────────┐
│            Presentation layer               │
│   Flutter widgets · Riverpod providers      │
│   feature screens · bottom nav shell        │
└────────────────┬────────────────────────────┘
                 │ depends on
┌────────────────▼────────────────────────────┐
│              Domain layer                   │
│   pure Dart · entities · use cases          │
│   repository interfaces · value objects     │
└────────────────┬────────────────────────────┘
                 │ implements
┌────────────────▼────────────────────────────┐
│               Data layer                    │
│   repository impls · datasources · models   │
│   SQLite · GPS · Auth · Supabase            │
└─────────────────────────────────────────────┘
```

---

## 3. Folder Structure

```
lib/
├── main.dart                          Entry point — ProviderScope
├── app.dart                           MaterialApp.router wired to GoRouter
│
├── core/
│   ├── constants/
│   │   ├── app_constants.dart
│   │   ├── h3_constants.dart
│   │   └── map_constants.dart
│   ├── error/
│   │   ├── exceptions.dart
│   │   └── failures.dart              Typed failure sealed class hierarchy
│   ├── extensions/
│   │   ├── latlng_extensions.dart
│   │   └── h3_extensions.dart
│   ├── router/
│   │   ├── app_router.dart            GoRouter config + auth redirect guard
│   │   └── route_names.dart           RouteNames + RoutePaths constants
│   ├── theme/
│   │   ├── app_theme.dart             Light + dark ThemeData
│   │   └── app_colors.dart
│   └── utils/
│       ├── result.dart                Result<T> sealed union (Success / Failure)
│       └── logger.dart
│
├── features/
│   ├── map/
│   │   ├── domain/
│   │   │   ├── entities/hex_tile.dart
│   │   │   ├── repositories/hex_repository.dart      (abstract interface)
│   │   │   └── usecases/
│   │   │       ├── get_revealed_tiles.dart
│   │   │       └── reveal_tiles_in_radius.dart
│   │   ├── data/
│   │   │   ├── datasources/hex_local_datasource.dart
│   │   │   ├── models/hex_tile_model.dart
│   │   │   └── repositories/hex_repository_impl.dart
│   │   └── presentation/
│   │       ├── providers/
│   │       │   ├── map_provider.dart
│   │       │   └── revealed_tiles_provider.dart
│   │       ├── screens/map_screen.dart
│   │       └── widgets/
│   │           ├── fog_overlay.dart
│   │           ├── hex_tile_layer.dart
│   │           └── map_controls.dart
│   │
│   ├── exploration/
│   │   ├── domain/
│   │   │   ├── entities/explore_session.dart
│   │   │   ├── repositories/exploration_repository.dart
│   │   │   └── usecases/
│   │   │       ├── start_exploration.dart
│   │   │       ├── stop_exploration.dart
│   │   │       └── process_gps_update.dart
│   │   ├── data/
│   │   │   ├── datasources/gps_datasource.dart
│   │   │   ├── models/explore_session_model.dart
│   │   │   └── repositories/exploration_repository_impl.dart
│   │   └── presentation/
│   │       ├── providers/
│   │       │   ├── exploration_provider.dart
│   │       │   └── gps_provider.dart
│   │       └── widgets/
│   │           ├── exploration_hud.dart
│   │           └── stats_bar.dart
│   │
│   ├── auth/
│   │   ├── domain/
│   │   │   ├── entities/user.dart
│   │   │   ├── repositories/auth_repository.dart
│   │   │   └── usecases/
│   │   │       ├── sign_in_with_google.dart
│   │   │       └── sign_out.dart
│   │   ├── data/
│   │   │   ├── datasources/auth_datasource.dart
│   │   │   ├── models/user_model.dart
│   │   │   └── repositories/auth_repository_impl.dart
│   │   └── presentation/
│   │       ├── providers/auth_provider.dart     ✓ Phase 2
│   │       ├── screens/login_screen.dart         ✓ Phase 2
│   │       └── widgets/google_sign_in_button.dart
│   │
│   ├── journal/
│   │   ├── domain/
│   │   │   ├── entities/journal_entry.dart       ✓ Phase 4
│   │   │   └── repositories/journal_repository.dart ✓ Phase 4
│   │   ├── data/
│   │   │   ├── datasources/journal_local_datasource.dart ✓ Phase 4
│   │   │   ├── models/journal_entry_model.dart    ✓ Phase 4
│   │   │   └── repositories/journal_repository_impl.dart ✓ Phase 4
│   │   └── presentation/
│   │       ├── providers/journal_provider.dart
│   │       └── screens/journal_screen.dart        ✓ Phase 2 (placeholder)
│   │
│   ├── achievement/
│   │   ├── domain/
│   │   │   ├── entities/achievement.dart          ✓ Phase 4
│   │   │   └── repositories/achievement_repository.dart ✓ Phase 4
│   │   ├── data/
│   │   │   ├── datasources/achievement_local_datasource.dart ✓ Phase 4
│   │   │   ├── models/achievement_model.dart      ✓ Phase 4
│   │   │   └── repositories/achievement_repository_impl.dart ✓ Phase 4
│   │   └── presentation/
│   │       ├── providers/achievement_provider.dart
│   │       └── screens/achievement_screen.dart    ✓ Phase 2 (placeholder)
│   │
│   ├── group/
│   │   ├── domain/
│   │   │   ├── entities/group.dart                ✓ Phase 4
│   │   │   └── repositories/group_repository.dart ✓ Phase 4
│   │   ├── data/
│   │   │   ├── datasources/group_local_datasource.dart ✓ Phase 4
│   │   │   ├── models/group_model.dart             ✓ Phase 4
│   │   │   └── repositories/group_repository_impl.dart ✓ Phase 4
│   │   └── presentation/
│   │       ├── providers/group_provider.dart
│   │       └── screens/group_screen.dart           ✓ Phase 2 (placeholder)
│   │
│   ├── profile/
│   │   ├── domain/
│   │   │   ├── entities/user_stats.dart
│   │   │   └── usecases/get_user_stats.dart
│   │   ├── data/
│   │   │   └── repositories/profile_repository_impl.dart
│   │   └── presentation/
│   │       ├── providers/profile_provider.dart
│   │       └── screens/profile_screen.dart         ✓ Phase 2 (placeholder)
│   │
│   ├── settings/
│   │   ├── domain/entities/app_settings.dart
│   │   ├── data/datasources/settings_datasource.dart
│   │   └── presentation/
│   │       ├── providers/settings_provider.dart
│   │       └── screens/settings_screen.dart        ✓ Phase 2 (placeholder)
│   │
│   └── splash/
│       └── presentation/screens/splash_screen.dart ✓ Phase 2
│
└── shared/
    ├── domain/value_objects/
    │   ├── h3_index.dart
    │   └── coordinates.dart
    ├── data/
    │   ├── local/
    │   │   ├── database_helper.dart               ✓ Phase 4 — singleton
    │   │   ├── database_providers.dart            ✓ Phase 4 — Riverpod wiring
    │   │   └── migrations/
    │   │       ├── migration.dart                 ✓ Phase 4 — interface
    │   │       └── v1_initial_schema.dart         ✓ Phase 4 — full DDL
    │   └── remote/
    │       └── supabase_client.dart
    └── presentation/widgets/
        ├── bottom_nav_shell.dart                  ✓ Phase 2
        ├── loading_indicator.dart
        └── error_widget.dart
```

---

## 4. State Management — Riverpod

| Provider type | Used for |
|---|---|
| `Provider` | Singletons: `DatabaseHelper`, datasources, repositories |
| `FutureProvider` | One-shot async loads (initial tile fetch) |
| `StreamProvider` | Continuous GPS position stream |
| `NotifierProvider` | Mutable state with methods (`ExplorationNotifier`) |
| `AsyncNotifierProvider` | Async mutable state (`AuthNotifier`) |

**Dependency chain:**
```
widget
  └── ref.watch(someNotifierProvider)
        └── someUseCase(ref.watch(someRepositoryProvider))
              └── SomeRepositoryImpl(ref.watch(someDatasourceProvider))
                    └── SomeDatasource(ref.watch(databaseHelperProvider))
```

All repository and datasource providers are declared in `lib/shared/data/local/database_providers.dart`.

---

## 5. Navigation — GoRouter

**Library:** `go_router ^13.2.0`

**Auth redirect guard:** GoRouter's `redirect` callback reads `AuthState` from Riverpod. A `_AuthNotifierListenable` bridges Riverpod state changes to GoRouter's `refreshListenable`.

**Route table:**

| Path | Name | Shell? | Guard |
|------|------|--------|-------|
| `/splash` | `splash` | No | Always accessible |
| `/login` | `login` | No | Redirect to `/map` if authenticated |
| `/map` | `map` | Yes | Redirect to `/login` if unauthenticated |
| `/journal` | `journal` | Yes | Redirect to `/login` if unauthenticated |
| `/group` | `group` | Yes | Redirect to `/login` if unauthenticated |
| `/achievement` | `achievement` | Yes | Redirect to `/login` if unauthenticated |
| `/profile` | `profile` | Yes | Redirect to `/login` if unauthenticated |
| `/settings` | `settings` | No | Redirect to `/login` if unauthenticated |

**Shell:** `ShellRoute` wraps the five tab screens in `BottomNavShell`, which uses `NavigationBar` (Material 3). Active tab index is derived from the current route location — no separate state.

---

## 6. Database — SQLite via sqflite

**Singleton:** `DatabaseHelper.instance` — opened once, reused across the app lifetime.

**PRAGMA configuration (set on every open):**
- `PRAGMA foreign_keys = ON` — enforces FK constraints
- `PRAGMA journal_mode = WAL` — write-ahead logging for concurrent reads

**Migration system:**
- Each migration implements the `Migration` interface (`version`, `up(db)`)
- `DatabaseHelper._onUpgrade` runs only migrations with `version > oldVersion`
- Migrations are ordered and append-only — never removed or reordered
- Current version: 1 (`V1InitialSchema`)

**Error handling:** All repository methods wrap datasource calls in `try/catch` and return `Result<T>` (a sealed `Success<T> | Failure<T>` union). No exceptions propagate to the presentation layer.

---

## 7. Map Engine — H3 + flutter_map

**H3** stores explored territory as hexagonal tile indexes rather than raw GPS coordinates. Default resolution: 9 (~174 m² per hex). Resolution is user-configurable (7–11) and stored in `settings.hex_resolution`.

**flutter_map** renders OpenStreetMap tiles. The fog overlay will be implemented as a custom `LayerOptions` that draws filled H3 polygons over unrevealed territory.

---

## 8. Key Dependencies

| Package | Version | Purpose |
|---|---|---|
| `flutter_map` | ^6.1.0 | Map rendering |
| `h3_flutter` | ^1.0.1 | H3 hex grid operations |
| `geolocator` | ^11.0.0 | GPS position stream |
| `flutter_riverpod` | ^2.5.1 | State management |
| `riverpod_annotation` | ^2.3.5 | Code generation |
| `sqflite` | ^2.3.2 | Local SQLite database |
| `go_router` | ^13.2.0 | Navigation |
| `google_sign_in` | ^6.2.1 | Authentication |
| `supabase_flutter` | ^2.5.0 | Cloud backup |
| `equatable` | ^2.0.5 | Value equality |
| `uuid` | ^4.4.0 | UUID generation |
| `build_runner` | ^2.4.11 | Code generation runner |
| `mocktail` | ^1.0.4 | Test mocking |

---

## 9. Testing Strategy

- **Unit tests:** use cases and repository impls (mocked datasources via `mocktail`)
- **Integration tests:** `DatabaseHelper` against a real in-memory SQLite instance
- **Widget tests:** Riverpod provider interactions via `ProviderContainer`
- Test files mirror `lib/` structure under `test/`

---

## 10. Phase Completion Log

| Phase | Deliverables | Status |
|-------|-------------|--------|
| 1 | Folder structure, `pubspec.yaml`, architecture decisions | ✓ |
| 2 | GoRouter config, `BottomNavShell`, 8 screen placeholders, `AuthNotifier` stub, `AppTheme` | ✓ |
| 3 | ERD, DDL, index strategy, Supabase alignment notes | ✓ |
| 4 | `DatabaseHelper`, migrations, `Result<T>`, `Failure` hierarchy, all models + datasources + repositories + Riverpod providers | ✓ |
| 5 | GPS service, exploration domain | Pending |
| 6 | H3 tile engine | Pending |
| 7 | flutter_map + fog overlay | Pending |
| 8 | Real Google Sign-In | Pending |
| 9 | Profile + Settings UI | Pending |
| 10 | Journal UI | Pending |
| 11 | Group + Achievement UI | Pending |
| 12 | Supabase sync | Pending |
