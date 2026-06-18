// lib/features/group/data/repositories/group_repository_impl.dart

import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/group.dart';
import '../../domain/repositories/group_repository.dart';
import '../datasources/group_local_datasource.dart';
import '../models/group_model.dart';

class GroupRepositoryImpl implements GroupRepository {
  const GroupRepositoryImpl(this._local);

  final GroupLocalDatasource _local;

  @override
  Future<Result<List<Group>>> getGroupsForUser(String userId) async {
    try {
      return Success(await _local.getGroupsForUser(userId));
    } catch (e) {
      return ResultFailure(DatabaseFailure('getGroupsForUser: $e'));
    }
  }

  @override
  Future<Result<Group>> getGroupById(String groupId) async {
    try {
      final g = await _local.getGroupById(groupId);
      if (g == null) return ResultFailure(NotFoundFailure('Group $groupId not found'));
      return Success(g);
    } catch (e) {
      return ResultFailure(DatabaseFailure('getGroupById: $e'));
    }
  }

  @override
  Future<Result<Group?>> getGroupByInviteCode(String code) async {
    try {
      return Success(await _local.getGroupByInviteCode(code));
    } catch (e) {
      return ResultFailure(DatabaseFailure('getGroupByInviteCode: $e'));
    }
  }

  @override
  Future<Result<void>> saveGroup(Group group) async {
    try {
      await _local.saveGroup(
        GroupModel(
          id: group.id,
          ownerId: group.ownerId,
          name: group.name,
          description: group.description,
          inviteCode: group.inviteCode,
          createdAt: group.createdAt,
          updatedAt: group.updatedAt,
        ),
      );
      return const Success(null);
    } catch (e) {
      return ResultFailure(DatabaseFailure('saveGroup: $e'));
    }
  }

  @override
  Future<Result<void>> deleteGroup(String groupId) async {
    try {
      await _local.deleteGroup(groupId);
      return const Success(null);
    } catch (e) {
      return ResultFailure(DatabaseFailure('deleteGroup: $e'));
    }
  }

  @override
  Future<Result<List<GroupMember>>> getMembersForGroup(
    String groupId,
  ) async {
    try {
      return Success(await _local.getMembersForGroup(groupId));
    } catch (e) {
      return ResultFailure(DatabaseFailure('getMembersForGroup: $e'));
    }
  }

  @override
  Future<Result<void>> saveMember(GroupMember member) async {
    try {
      await _local.saveMember(
        GroupMemberModel(
          id: member.id,
          groupId: member.groupId,
          userId: member.userId,
          role: member.role,
          joinedAt: member.joinedAt,
        ),
      );
      return const Success(null);
    } catch (e) {
      return ResultFailure(DatabaseFailure('saveMember: $e'));
    }
  }

  @override
  Future<Result<void>> removeMember(String groupId, String userId) async {
    try {
      await _local.removeMember(groupId, userId);
      return const Success(null);
    } catch (e) {
      return ResultFailure(DatabaseFailure('removeMember: $e'));
    }
  }
}