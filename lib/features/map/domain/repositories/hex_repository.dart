// lib/features/map/domain/repositories/hex_repository.dart

import '../../../../core/utils/result.dart';
import '../entities/hex_tile.dart';

abstract interface class HexRepository {
  /// Returns all revealed tiles for [userId].
  Future<Result<List<HexTile>>> getTilesForUser(String userId);

  /// Upserts a tile. Increments visit_count on conflict.
  Future<Result<void>> upsertTile(HexTile tile);

  /// Batch upsert — used on first-install radius reveal.
  Future<Result<void>> upsertTiles(List<HexTile> tiles);

  /// Returns tiles not yet pushed to Supabase.
  Future<Result<List<HexTile>>> getUnsyncedTiles(String userId);

  /// Marks a list of tiles as synced.
  Future<Result<void>> markSynced(List<String> h3Indexes, String userId);

  /// Returns the total count of revealed tiles for [userId].
  Future<Result<int>> getTileCount(String userId);
}