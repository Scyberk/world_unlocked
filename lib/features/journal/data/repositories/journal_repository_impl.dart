// lib/features/journal/data/repositories/journal_repository_impl.dart

import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/journal_entry.dart';
import '../../domain/repositories/journal_repository.dart';
import '../datasources/journal_local_datasource.dart';
import '../models/journal_entry_model.dart';

class JournalRepositoryImpl implements JournalRepository {
  const JournalRepositoryImpl(this._local);

  final JournalLocalDatasource _local;

  @override
  Future<Result<List<JournalEntry>>> getEntriesForUser(String userId) async {
    try {
      return Success(await _local.getEntriesForUser(userId));
    } catch (e) {
      return ResultFailure(DatabaseFailure('getEntriesForUser: $e'));
    }
  }

  @override
  Future<Result<List<JournalEntry>>> getEntriesForHex(
    String h3Index,
    String userId,
  ) async {
    try {
      return Success(await _local.getEntriesForHex(h3Index, userId));
    } catch (e) {
      return ResultFailure(DatabaseFailure('getEntriesForHex: $e'));
    }
  }

  @override
  Future<Result<JournalEntry>> getEntryById(String id) async {
    try {
      final entry = await _local.getEntryById(id);
      if (entry == null) {
        return ResultFailure(NotFoundFailure('Journal entry $id not found'));
      }
      return Success(entry);
    } catch (e) {
      return ResultFailure(DatabaseFailure('getEntryById: $e'));
    }
  }

  @override
  Future<Result<void>> saveEntry(JournalEntry entry) async {
    try {
      await _local.saveEntry(JournalEntryModel.fromEntity(entry));
      return const Success(null);
    } catch (e) {
      return ResultFailure(DatabaseFailure('saveEntry: $e'));
    }
  }

  @override
  Future<Result<void>> softDeleteEntry(String id, String userId) async {
    try {
      await _local.softDeleteEntry(id, userId);
      return const Success(null);
    } catch (e) {
      return ResultFailure(DatabaseFailure('softDeleteEntry: $e'));
    }
  }
}