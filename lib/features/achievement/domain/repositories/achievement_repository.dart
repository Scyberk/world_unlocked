// lib/features/achievement/domain/repositories/achievement_repository.dart

import '../../../../core/utils/result.dart';
import '../entities/achievement.dart';

abstract interface class AchievementRepository {
  Future<Result<List<Achievement>>> getAllAchievements();
  Future<Result<List<UserAchievement>>> getUserAchievements(String userId);
  Future<Result<void>> upsertUserAchievement(UserAchievement ua);
  Future<Result<UserAchievement?>> getUserAchievementByKey(
    String userId,
    String achievementKey,
  );
}