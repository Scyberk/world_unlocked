// lib/features/map/data/models/hex_tile_model.dart

import '../../domain/entities/hex_tile.dart';

class HexTileModel extends HexTile {
  const HexTileModel({
    required super.h3Index,
    required super.userId,
    required super.firstVisitedAt,
    required super.visitCount,
    required super.lastVisitedAt,
    required super.synced,
  });

  factory HexTileModel.fromMap(Map<String, dynamic> map) => HexTileModel(
        h3Index: map['h3_index'] as String,
        userId: map['user_id'] as String,
        firstVisitedAt: DateTime.fromMillisecondsSinceEpoch(
          map['first_visited_at'] as int,
        ),
        visitCount: map['visit_count'] as int,
        lastVisitedAt: DateTime.fromMillisecondsSinceEpoch(
          map['last_visited_at'] as int,
        ),
        synced: (map['synced'] as int) == 1,
      );

  Map<String, dynamic> toMap() => {
        'h3_index': h3Index,
        'user_id': userId,
        'first_visited_at': firstVisitedAt.millisecondsSinceEpoch,
        'visit_count': visitCount,
        'last_visited_at': lastVisitedAt.millisecondsSinceEpoch,
        'synced': synced ? 1 : 0,
      };

  factory HexTileModel.fromEntity(HexTile entity) => HexTileModel(
        h3Index: entity.h3Index,
        userId: entity.userId,
        firstVisitedAt: entity.firstVisitedAt,
        visitCount: entity.visitCount,
        lastVisitedAt: entity.lastVisitedAt,
        synced: entity.synced,
      );
}