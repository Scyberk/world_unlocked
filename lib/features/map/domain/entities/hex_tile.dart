// lib/features/map/domain/entities/hex_tile.dart

import 'package:equatable/equatable.dart';

class HexTile extends Equatable {
  const HexTile({
    required this.h3Index,
    required this.userId,
    required this.firstVisitedAt,
    required this.visitCount,
    required this.lastVisitedAt,
    required this.synced,
  });

  final String h3Index;
  final String userId;
  final DateTime firstVisitedAt;
  final int visitCount;
  final DateTime lastVisitedAt;
  final bool synced;

  HexTile copyWith({
    int? visitCount,
    DateTime? lastVisitedAt,
    bool? synced,
  }) =>
      HexTile(
        h3Index: h3Index,
        userId: userId,
        firstVisitedAt: firstVisitedAt,
        visitCount: visitCount ?? this.visitCount,
        lastVisitedAt: lastVisitedAt ?? this.lastVisitedAt,
        synced: synced ?? this.synced,
      );

  @override
  List<Object?> get props => [h3Index, userId];
}