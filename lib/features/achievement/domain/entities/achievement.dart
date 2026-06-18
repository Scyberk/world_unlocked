// lib/features/achievement/domain/entities/achievement.dart

import 'package:equatable/equatable.dart';

class Achievement extends Equatable {
  const Achievement({
    required this.id,
    required this.key,
    required this.name,
    required this.description,
    required this.category,
    required this.icon,
    required this.sortOrder,
  });

  final String id;
  final String key;
  final String name;
  final String description;
  final String category;
  final String icon;
  final int sortOrder;

  @override
  List<Object?> get props => [id];
}

class UserAchievement extends Equatable {
  const UserAchievement({
    required this.id,
    required this.userId,
    required this.achievementId,
    this.unlockedAt,
    required this.progress,
    required this.target,
  });

  final String id;
  final String userId;
  final String achievementId;
  final DateTime? unlockedAt;
  final int progress;
  final int target;

  bool get isUnlocked => unlockedAt != null;
  double get progressFraction =>
      target > 0 ? (progress / target).clamp(0.0, 1.0) : 0.0;

  @override
  List<Object?> get props => [id];
}