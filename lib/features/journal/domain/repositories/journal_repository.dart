// lib/features/journal/domain/repositories/journal_repository.dart

import '../../../../core/utils/result.dart';
import '../entities/journal_entry.dart';

abstract interface class JournalRepository {
  Future<Result<List<JournalEntry>>> getEntriesForUser(String userId);
  Future<Result<List<JournalEntry>>> getEntriesForHex(
    String h3Index,
    String userId,
  );
  Future<Result<JournalEntry>> getEntryById(String id);
  Future<Result<void>> saveEntry(JournalEntry entry);
  Future<Result<void>> softDeleteEntry(String id, String userId);
}