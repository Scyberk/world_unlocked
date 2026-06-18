// lib/features/achievement/data/models/achievement_model.dart

import '../../domain/entities/achievement.dart';

class AchievementModel extends Achievement {
  const AchievementModel({
    required super.id,
    required super.key,
    required super.name,
    required super.description,
    required super.category,
    required super.icon,
    required super.sortOrder,
  });

  factory AchievementModel.fromMap(Map<String, dynamic> m) => AchievementModel(
        id: m['id'] as String,
        key: m['key'] as String,
        name: m['name'] as String,
        description: m['description'] as String,
        category: m['category'] as String,
        icon: m['icon'] as String,
        sortOrder: m['sort_order'] as int,
      );
}

class UserAchievementModel extends UserAchievement {
  const UserAchievementModel({
    required super.id,
    required super.userId,
    required super.achievementId,
    super.unlockedAt,
    required super.progress,
    required super.target,
  });

  factory UserAchievementModel.fromMap(Map<String, dynamic> m) =>
      UserAchievementModel(
        id: m['id'] as String,
        userId: m['user_id'] as String,
        achievementId: m['achievement_id'] as String,
        unlockedAt: m['unlocked_at'] != null
            ? DateTime.fromMillisecondsSinceEpoch(m['unlocked_at'] as int)
            : null,
        progress: m['progress'] as int,
        target: m['target'] as int,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'achievement_id': achievementId,
        'unlocked_at': unlockedAt?.millisecondsSinceEpoch,
        'progress': progress,
        'target': target,
      };
}