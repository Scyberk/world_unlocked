// lib/features/journal/domain/entities/journal_entry.dart

import 'package:equatable/equatable.dart';

class JournalEntry extends Equatable {
  const JournalEntry({
    required this.id,
    required this.userId,
    this.h3Index,
    required this.title,
    required this.body,
    this.mood,
    required this.photoUrls,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String userId;
  final String? h3Index;
  final String title;
  final String body;
  final String? mood;
  final List<String> photoUrls;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  bool get isDeleted => deletedAt != null;

  JournalEntry copyWith({
    String? title,
    String? body,
    String? mood,
    List<String>? photoUrls,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) =>
      JournalEntry(
        id: id,
        userId: userId,
        h3Index: h3Index,
        title: title ?? this.title,
        body: body ?? this.body,
        mood: mood ?? this.mood,
        photoUrls: photoUrls ?? this.photoUrls,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt ?? this.deletedAt,
      );

  @override
  List<Object?> get props => [id];
}