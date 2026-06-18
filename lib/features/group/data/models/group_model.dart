// lib/features/group/data/models/group_model.dart

import '../../domain/entities/group.dart';

class GroupModel extends Group {
  const GroupModel({
    required super.id,
    required super.ownerId,
    required super.name,
    required super.description,
    required super.inviteCode,
    required super.createdAt,
    required super.updatedAt,
  });

  factory GroupModel.fromMap(Map<String, dynamic> m) => GroupModel(
        id: m['id'] as String,
        ownerId: m['owner_id'] as String,
        name: m['name'] as String,
        description: m['description'] as String? ?? '',
        inviteCode: m['invite_code'] as String,
        createdAt: DateTime.fromMillisecondsSinceEpoch(m['created_at'] as int),
        updatedAt: DateTime.fromMillisecondsSinceEpoch(m['updated_at'] as int),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'owner_id': ownerId,
        'name': name,
        'description': description,
        'invite_code': inviteCode,
        'created_at': createdAt.millisecondsSinceEpoch,
        'updated_at': updatedAt.millisecondsSinceEpoch,
      };
}

class GroupMemberModel extends GroupMember {
  const GroupMemberModel({
    required super.id,
    required super.groupId,
    required super.userId,
    required super.role,
    required super.joinedAt,
  });

  factory GroupMemberModel.fromMap(Map<String, dynamic> m) => GroupMemberModel(
        id: m['id'] as String,
        groupId: m['group_id'] as String,
        userId: m['user_id'] as String,
        role: GroupRole.values.byName(m['role'] as String? ?? 'member'),
        joinedAt: DateTime.fromMillisecondsSinceEpoch(m['joined_at'] as int),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'group_id': groupId,
        'user_id': userId,
        'role': role.name,
        'joined_at': joinedAt.millisecondsSinceEpoch,
      };
}