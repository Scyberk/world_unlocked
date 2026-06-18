// lib/features/achievement/data/datasources/achievement_local_datasource.dart

import '../../../../shared/data/local/database_helper.dart';
import '../models/achievement_model.dart';

class AchievementLocalDatasource {
  const AchievementLocalDatasource(this._db);

  final DatabaseHelper _db;

  Future<List<AchievementModel>> getAllAchievements() async {
    final rows = await _db.query(
      'achievements',
      orderBy: 'sort_order ASC',
    );
    return rows.map(AchievementModel.fromMap).toList();
  }

  Future<List<UserAchievementModel>> getUserAchievements(
    String userId,
  ) async {
    final rows = await _db.query(
      'user_achievements',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    return rows.map(UserAchievementModel.fromMap).toList();
  }

  Future<void> upsertUserAchievement(UserAchievementModel ua) async {
    await _db.insert('user_achievements', ua.toMap());
  }

  Future<UserAchievementModel?> getUserAchievementByKey(
    String userId,
    String achievementKey,
  ) async {
    final rows = await _db.rawQuery('''
      SELECT ua.*
        FROM user_achievements ua
        JOIN achievements a ON a.id = ua.achievement_id
       WHERE ua.user_id = ? AND a.key = ?
       LIMIT 1
    ''', [userId, achievementKey]);
    if (rows.isEmpty) return null;
    return UserAchievementModel.fromMap(rows.first);
  }
}