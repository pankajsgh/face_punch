import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'database_tables.dart';

class DatabaseConfig {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  static Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'offline_face_punch.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(DatabaseTables.createUsersTable);
        await db.execute(DatabaseTables.createLoginTable);
        await db.execute(DatabaseTables.createEmployeesTable);
        await db.execute(DatabaseTables.createAttendanceTable);
      },
    );
  }

  static Future<void> clearAllData() async {

    await _database?.transaction((txn) async {
      await txn.delete(DatabaseTables.createUsersTable);
      await txn.delete(DatabaseTables.createLoginTable);
      await txn.delete(DatabaseTables.createEmployeesTable);
      await txn.delete(DatabaseTables.createUsersTable);
      // Add your other table names here
    });
  }
}
