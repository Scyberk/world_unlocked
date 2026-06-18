// lib/features/journal/data/datasources/journal_local_datasource.dart

import '../../../../shared/data/local/database_helper.dart';
import '../models/journal_entry_model.dart';

class JournalLocalDatasource {
  const JournalLocalDatasource(this._db);

  final DatabaseHelper _db;
  static const String _table = 'journal_entries';

  Future<List<JournalEntryModel>> getEntriesForUser(String userId) async {
    final rows = await _db.query(
      _table,
      where: 'user_id = ? AND deleted_at IS NULL',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
    return rows.map(JournalEntryModel.fromMap).toList();
  }

  Future<List<JournalEntryModel>> getEntriesForHex(
    String h3Index,
    String userId,
  ) async {
    final rows = await _db.query(
      _table,
      where: 'h3_index = ? AND user_id = ? AND deleted_at IS NULL',
      whereArgs: [h3Index, userId],
      orderBy: 'created_at DESC',
    );
    return rows.map(JournalEntryModel.fromMap).toList();
  }

  Future<JournalEntryModel?> getEntryById(String id) async {
    final rows = await _db.query(
      _table,
      where: 'id = ? AND deleted_at IS NULL',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return JournalEntryModel.fromMap(rows.first);
  }

  Future<void> saveEntry(JournalEntryModel entry) async {
    await _db.insert(_table, entry.toMap());
  }

  Future<void> softDeleteEntry(String id, String userId) async {
    await _db.update(
      _table,
      {'deleted_at': DateTime.now().millisecondsSinceEpoch},
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }
}