// lib/features/group/domain/entities/group.dart

import 'package:equatable/equatable.dart';

class Group extends Equatable {
  const Group({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.description,
    required this.inviteCode,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String ownerId;
  final String name;
  final String description;
  final String inviteCode;
  final DateTime createdAt;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [id];
}

enum GroupRole { owner, admin, member }

class GroupMember extends Equatable {
  const GroupMember({
    required this.id,
    required this.groupId,
    required this.userId,
    required this.role,
    required this.joinedAt,
  });

  final String id;
  final String groupId;
  final String userId;
  final GroupRole role;
  final DateTime joinedAt;

  @override
  List<Object?> get props => [id];
}