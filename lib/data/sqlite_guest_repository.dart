import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'guest_repository.dart';
import '../models/guest_entry.dart';
import '../models/guest_status.dart';

/// SQLite implementation of GuestRepository.
class SqliteGuestRepository implements GuestRepository {
  static const String _tableName = 'guest_entries';
  static const int _databaseVersion = 1;
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    try {
      // Initialize FFI for desktop platforms (Windows, Linux, macOS)
      if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
        sqfliteFfiInit();
        databaseFactory = databaseFactoryFfi;
      }

      final databasesPath = await getDatabasesPath();
      final path = join(databasesPath, 'gate_monitor.db');

      return await openDatabase(
        path,
        version: _databaseVersion,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE $_tableName (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              guestName TEXT NOT NULL,
              apartment TEXT NOT NULL,
              personCount INTEGER NOT NULL,
              status TEXT NOT NULL CHECK(status IN ('BEACH', 'CONDO')),
              timestamp TEXT NOT NULL
            )
          ''');
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          // Handle database upgrades if needed in the future
          if (oldVersion < newVersion) {
            // Add migration logic here if needed
          }
        },
      );
    } catch (e) {
      // Log error and rethrow
      debugPrint('Error initializing SQLite database: $e');
      rethrow;
    }
  }

  @override
  Future<int> insertEntry(GuestEntry entry) async {
    final db = await database;
    final map = entry.toMap();
    map.remove('id'); // Remove id for auto-increment
    return await db.insert(_tableName, map);
  }

  @override
  Future<List<GuestEntry>> getAllEntriesSorted() async {
    final db = await database;
    final maps = await db.query(
      _tableName,
      orderBy: "CASE WHEN status = 'BEACH' THEN 0 ELSE 1 END, timestamp DESC",
    );
    return maps.map((map) => GuestEntry.fromMap(map)).toList();
  }

  @override
  Future<List<GuestEntry>> getTodayEntriesSorted(DateTime nowUtc) async {
    final db = await database;
    final todayStart = DateTime.utc(
      nowUtc.year,
      nowUtc.month,
      nowUtc.day,
    ).toIso8601String();
    final todayEnd = DateTime.utc(
      nowUtc.year,
      nowUtc.month,
      nowUtc.day + 1,
    ).toIso8601String();

    final maps = await db.query(
      _tableName,
      where: 'timestamp >= ? AND timestamp < ?',
      whereArgs: [todayStart, todayEnd],
      orderBy: "CASE WHEN status = 'BEACH' THEN 0 ELSE 1 END, timestamp DESC",
    );
    return maps.map((map) => GuestEntry.fromMap(map)).toList();
  }

  @override
  Future<List<GuestEntry>> getAllEntriesByDateDescending() async {
    final db = await database;
    final maps = await db.query(
      _tableName,
      orderBy: 'timestamp DESC',
    );
    return maps.map((map) => GuestEntry.fromMap(map)).toList();
  }

  @override
  Future<void> updateStatus(int id, GuestStatus status) async {
    final db = await database;
    await db.update(
      _tableName,
      {'status': GuestStatusUtils.toRaw(status)},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> cleanupOldEntries(DateTime nowUtc) async {
    final db = await database;
    final cutoffDate = nowUtc.subtract(const Duration(days: 90)).toIso8601String();
    await db.delete(
      _tableName,
      where: 'timestamp < ?',
      whereArgs: [cutoffDate],
    );
  }

  /// Closes the database connection (useful for testing).
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}


