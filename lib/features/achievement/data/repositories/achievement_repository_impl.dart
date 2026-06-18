// lib/features/achievement/data/repositories/achievement_repository_impl.dart

import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/achievement.dart';
import '../../domain/repositories/achievement_repository.dart';
import '../datasources/achievement_local_datasource.dart';
import '../models/achievement_model.dart';

class AchievementRepositoryImpl implements AchievementRepository {
  const AchievementRepositoryImpl(this._local);

  final AchievementLocalDatasource _local;

  @override
  Future<Result<List<Achievement>>> getAllAchievements() async {
    try {
      return Success(await _local.getAllAchievements());
    } catch (e) {
      return ResultFailure(DatabaseFailure('getAllAchievements: $e'));
    }
  }

  @override
  Future<Result<List<UserAchievement>>> getUserAchievements(
    String userId,
  ) async {
    try {
      return Success(await _local.getUserAchievements(userId));
    } catch (e) {
      return ResultFailure(DatabaseFailure('getUserAchievements: $e'));
    }
  }

  @override
  Future<Result<void>> upsertUserAchievement(UserAchievement ua) async {
    try {
      await _local.upsertUserAchievement(
        UserAchievementModel(
          id: ua.id,
          userId: ua.userId,
          achievementId: ua.achievementId,
          unlockedAt: ua.unlockedAt,
          progress: ua.progress,
          target: ua.target,
        ),
      );
      return const Success(null);
    } catch (e) {
      return ResultFailure(DatabaseFailure('upsertUserAchievement: $e'));
    }
  }

  @override
  Future<Result<UserAchievement?>> getUserAchievementByKey(
    String userId,
    String achievementKey,
  ) async {
    try {
      final result =
          await _local.getUserAchievementByKey(userId, achievementKey);
      return Success(result);
    } catch (e) {
      return ResultFailure(DatabaseFailure('getUserAchievementByKey: $e'));
    }
  }
}