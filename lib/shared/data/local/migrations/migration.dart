// lib/shared/data/local/migrations/migration.dart

import 'package:sqflite/sqflite.dart';

abstract interface class Migration {
  int get version;
  Future<void> up(Database db);
}