// lib/shared/data/local/database_providers.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../achievement/data/datasources/achievement_local_datasource.dart';
import '../../../achievement/data/repositories/achievement_repository_impl.dart';
import '../../../achievement/domain/repositories/achievement_repository.dart';
import '../../../group/data/datasources/group_local_datasource.dart';
import '../../../group/data/repositories/group_repository_impl.dart';
import '../../../group/domain/repositories/group_repository.dart';
import '../../../journal/data/datasources/journal_local_datasource.dart';
import '../../../journal/data/repositories/journal_repository_impl.dart';
import '../../../journal/domain/repositories/journal_repository.dart';
import '../../../map/data/datasources/hex_local_datasource.dart';
import '../../../map/data/repositories/hex_repository_impl.dart';
import '../../../map/domain/repositories/hex_repository.dart';
import '../../../../shared/data/local/database_helper.dart';

// ── Core ──────────────────────────────────────────────────────────────────────

final databaseHelperProvider = Provider<DatabaseHelper>(
  (_) => DatabaseHelper.instance,
);

// ── Datasources ───────────────────────────────────────────────────────────────

final hexLocalDatasourceProvider = Provider<HexLocalDatasource>(
  (ref) => HexLocalDatasource(ref.watch(databaseHelperProvider)),
);

final journalLocalDatasourceProvider = Provider<JournalLocalDatasource>(
  (ref) => JournalLocalDatasource(ref.watch(databaseHelperProvider)),
);

final achievementLocalDatasourceProvider =
    Provider<AchievementLocalDatasource>(
  (ref) => AchievementLocalDatasource(ref.watch(databaseHelperProvider)),
);

final groupLocalDatasourceProvider = Provider<GroupLocalDatasource>(
  (ref) => GroupLocalDatasource(ref.watch(databaseHelperProvider)),
);

// ── Repositories ──────────────────────────────────────────────────────────────

final hexRepositoryProvider = Provider<HexRepository>(
  (ref) => HexRepositoryImpl(ref.watch(hexLocalDatasourceProvider)),
);

final journalRepositoryProvider = Provider<JournalRepository>(
  (ref) => JournalRepositoryImpl(ref.watch(journalLocalDatasourceProvider)),
);

final achievementRepositoryProvider = Provider<AchievementRepository>(
  (ref) => AchievementRepositoryImpl(
    ref.watch(achievementLocalDatasourceProvider),
  ),
);

final groupRepositoryProvider = Provider<GroupRepository>(
  (ref) => GroupRepositoryImpl(ref.watch(groupLocalDatasourceProvider)),
);