// lib/features/map/data/repositories/hex_repository_impl.dart

import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/hex_tile.dart';
import '../../domain/repositories/hex_repository.dart';
import '../datasources/hex_local_datasource.dart';
import '../models/hex_tile_model.dart';

class HexRepositoryImpl implements HexRepository {
  const HexRepositoryImpl(this._local);

  final HexLocalDatasource _local;

  @override
  Future<Result<List<HexTile>>> getTilesForUser(String userId) async {
    try {
      final tiles = await _local.getTilesForUser(userId);
      return Success(tiles);
    } catch (e) {
      return ResultFailure(DatabaseFailure('getTilesForUser failed: $e'));
    }
  }

  @override
  Future<Result<void>> upsertTile(HexTile tile) async {
    try {
      await _local.upsertTile(HexTileModel.fromEntity(tile));
      return const Success(null);
    } catch (e) {
      return ResultFailure(DatabaseFailure('upsertTile failed: $e'));
    }
  }

  @override
  Future<Result<void>> upsertTiles(List<HexTile> tiles) async {
    try {
      await _local.upsertTiles(
        tiles.map(HexTileModel.fromEntity).toList(),
      );
      return const Success(null);
    } catch (e) {
      return ResultFailure(DatabaseFailure('upsertTiles failed: $e'));
    }
  }

  @override
  Future<Result<List<HexTile>>> getUnsyncedTiles(String userId) async {
    try {
      final tiles = await _local.getUnsyncedTiles(userId);
      return Success(tiles);
    } catch (e) {
      return ResultFailure(DatabaseFailure('getUnsyncedTiles failed: $e'));
    }
  }

  @override
  Future<Result<void>> markSynced(
    List<String> h3Indexes,
    String userId,
  ) async {
    try {
      await _local.markSynced(h3Indexes, userId);
      return const Success(null);
    } catch (e) {
      return ResultFailure(DatabaseFailure('markSynced failed: $e'));
    }
  }

  @override
  Future<Result<int>> getTileCount(String userId) async {
    try {
      final count = await _local.getTileCount(userId);
      return Success(count);
    } catch (e) {
      return ResultFailure(DatabaseFailure('getTileCount failed: $e'));
    }
  }
}