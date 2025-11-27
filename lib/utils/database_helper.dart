import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// Helper class for database initialization and utilities.
class DatabaseHelper {
  /// Ensures the database directory exists.
  static Future<String> ensureDatabasePath() async {
    final databasesPath = await getDatabasesPath();
    return databasesPath;
  }

  /// Gets the database file path.
  static Future<String> getDatabasePath(String dbName) async {
    final databasesPath = await getDatabasesPath();
    return join(databasesPath, dbName);
  }
}

