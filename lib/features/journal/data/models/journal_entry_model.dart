// lib/features/journal/data/models/journal_entry_model.dart

import 'dart:convert';

import '../../domain/entities/journal_entry.dart';

class JournalEntryModel extends JournalEntry {
  const JournalEntryModel({
    required super.id,
    required super.userId,
    super.h3Index,
    required super.title,
    required super.body,
    super.mood,
    required super.photoUrls,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
  });

  factory JournalEntryModel.fromMap(Map<String, dynamic> map) {
    final rawUrls = map['photo_urls'] as String? ?? '[]';
    final decoded = jsonDecode(rawUrls);
    final urls = (decoded as List).cast<String>();

    return JournalEntryModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      h3Index: map['h3_index'] as String?,
      title: map['title'] as String? ?? '',
      body: map['body'] as String? ?? '',
      mood: map['mood'] as String?,
      photoUrls: urls,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
      deletedAt: map['deleted_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['deleted_at'] as int)
          : null,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'h3_index': h3Index,
        'title': title,
        'body': body,
        'mood': mood,
        'photo_urls': jsonEncode(photoUrls),
        'created_at': createdAt.millisecondsSinceEpoch,
        'updated_at': updatedAt.millisecondsSinceEpoch,
        'deleted_at': deletedAt?.millisecondsSinceEpoch,
      };

  factory JournalEntryModel.fromEntity(JournalEntry e) => JournalEntryModel(
        id: e.id,
        userId: e.userId,
        h3Index: e.h3Index,
        title: e.title,
        body: e.body,
        mood: e.mood,
        photoUrls: e.photoUrls,
        createdAt: e.createdAt,
        updatedAt: e.updatedAt,
        deletedAt: e.deletedAt,
      );
}