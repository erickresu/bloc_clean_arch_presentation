import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Opens the local SQLite file that stores registered users.
/// The file lives on the device, so accounts survive app restarts.
class AuthDatabase {
  static const fileName = 'auth.db';

  static Future<Database> open() async {
    final path = join(await getDatabasesPath(), fileName);
    return openDatabase(path, version: 1, onCreate: createTables);
  }

  /// Runs once, the first time the database file is created.
  static Future<void> createTables(Database db, int version) {
    return db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        salt TEXT NOT NULL
      )
    ''');
  }
}
