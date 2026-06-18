// lib/features/group/data/datasources/group_local_datasource.dart

import '../../../../shared/data/local/database_helper.dart';
import '../models/group_model.dart';

class GroupLocalDatasource {
  const GroupLocalDatasource(this._db);

  final DatabaseHelper _db;

  Future<List<GroupModel>> getGroupsForUser(String userId) async {
    final rows = await _db.rawQuery('''
      SELECT g.*
        FROM groups g
        JOIN group_members gm ON gm.group_id = g.id
       WHERE gm.user_id = ?
       ORDER BY g.created_at DESC
    ''', [userId]);
    return rows.map(GroupModel.fromMap).toList();
  }

  Future<GroupModel?> getGroupById(String groupId) async {
    final rows = await _db.query(
      'groups',
      where: 'id = ?',
      whereArgs: [groupId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return GroupModel.fromMap(rows.first);
  }

  Future<GroupModel?> getGroupByInviteCode(String code) async {
    final rows = await _db.query(
      'groups',
      where: 'invite_code = ?',
      whereArgs: [code],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return GroupModel.fromMap(rows.first);
  }

  Future<void> saveGroup(GroupModel group) async {
    await _db.insert('groups', group.toMap());
  }

  Future<void> deleteGroup(String groupId) async {
    await _db.delete('groups', where: 'id = ?', whereArgs: [groupId]);
  }

  Future<List<GroupMemberModel>> getMembersForGroup(String groupId) async {
    final rows = await _db.query(
      'group_members',
      where: 'group_id = ?',
      whereArgs: [groupId],
    );
    return rows.map(GroupMemberModel.fromMap).toList();
  }

  Future<void> saveMember(GroupMemberModel member) async {
    await _db.insert('group_members', member.toMap());
  }

  Future<void> removeMember(String groupId, String userId) async {
    await _db.delete(
      'group_members',
      where: 'group_id = ? AND user_id = ?',
      whereArgs: [groupId, userId],
    );
  }
}