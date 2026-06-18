// lib/features/map/data/datasources/hex_local_datasource.dart

import 'package:sqflite/sqflite.dart';

import '../../../../shared/data/local/database_helper.dart';
import '../models/hex_tile_model.dart';

class HexLocalDatasource {
  const HexLocalDatasource(this._db);

  final DatabaseHelper _db;

  static const String _table = 'visited_hexes';

  Future<List<HexTileModel>> getTilesForUser(String userId) async {
    final rows = await _db.query(
      _table,
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    return rows.map(HexTileModel.fromMap).toList();
  }

  Future<void> upsertTile(HexTileModel tile) async {
    final db = await _db.database;
    await db.rawInsert('''
      INSERT INTO $_table
        (h3_index, user_id, first_visited_at, visit_count, last_visited_at, synced)
      VALUES (?, ?, ?, 1, ?, 0)
      ON CONFLICT(h3_index, user_id) DO UPDATE SET
        visit_count     = visit_count + 1,
        last_visited_at = excluded.last_visited_at,
        synced          = 0
    ''', [
      tile.h3Index,
      tile.userId,
      tile.firstVisitedAt.millisecondsSinceEpoch,
      tile.lastVisitedAt.millisecondsSinceEpoch,
    ]);
  }

  Future<void> upsertTiles(List<HexTileModel> tiles) async {
    final db = await _db.database;
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final tile in tiles) {
        batch.rawInsert('''
          INSERT INTO $_table
            (h3_index, user_id, first_visited_at, visit_count, last_visited_at, synced)
          VALUES (?, ?, ?, 1, ?, 0)
          ON CONFLICT(h3_index, user_id) DO UPDATE SET
            visit_count     = visit_count + 1,
            last_visited_at = excluded.last_visited_at,
            synced          = 0
        ''', [
          tile.h3Index,
          tile.userId,
          tile.firstVisitedAt.millisecondsSinceEpoch,
          tile.lastVisitedAt.millisecondsSinceEpoch,
        ]);
      }
      await batch.commit(noResult: true);
    });
  }

  Future<List<HexTileModel>> getUnsyncedTiles(String userId) async {
    final rows = await _db.query(
      _table,
      where: 'synced = 0 AND user_id = ?',
      whereArgs: [userId],
    );
    return rows.map(HexTileModel.fromMap).toList();
  }

  Future<void> markSynced(List<String> h3Indexes, String userId) async {
    if (h3Indexes.isEmpty) return;
    final db = await _db.database;
    final placeholders = List.filled(h3Indexes.length, '?').join(', ');
    await db.rawUpdate('''
      UPDATE $_table
         SET synced = 1
       WHERE user_id = ?
         AND h3_index IN ($placeholders)
    ''', [userId, ...h3Indexes]);
  }

  Future<int> getTileCount(String userId) async {
    final rows = await _db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM $_table WHERE user_id = ?',
      [userId],
    );
    return (rows.first['cnt'] as int?) ?? 0;
  }
}