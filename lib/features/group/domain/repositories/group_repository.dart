// lib/features/group/domain/repositories/group_repository.dart

import '../../../../core/utils/result.dart';
import '../entities/group.dart';

abstract interface class GroupRepository {
  Future<Result<List<Group>>> getGroupsForUser(String userId);
  Future<Result<Group>> getGroupById(String groupId);
  Future<Result<Group?>> getGroupByInviteCode(String code);
  Future<Result<void>> saveGroup(Group group);
  Future<Result<void>> deleteGroup(String groupId);
  Future<Result<List<GroupMember>>> getMembersForGroup(String groupId);
  Future<Result<void>> saveMember(GroupMember member);
  Future<Result<void>> removeMember(String groupId, String userId);
}