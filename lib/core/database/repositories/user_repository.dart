import 'package:face_punch/core/database/database_config.dart';
import 'package:face_punch/core/database/database_tables.dart';
import 'package:face_punch/core/models/user_model.dart';
import 'package:sqflite/sqflite.dart';

class UserRepository {
  static Future<UserModel?> getUserByUid(String uid) async {
    final db = await DatabaseConfig.database;
    final res = await db.query(
      DatabaseTables.users,
      where: 'id = ?',
      whereArgs: [uid],
    );
    if (res.isNotEmpty) {
      return UserModel.fromMap(res.first);
    }
    return null;
  }

  static Future<UserModel?> getUserByMobile(String mobile) async {
    final db = await DatabaseConfig.database;
    final res = await db.query(
      DatabaseTables.users,
      where: 'mobile = ?',
      whereArgs: [mobile],
    );
    if (res.isNotEmpty) {
      return UserModel.fromMap(res.first);
    }
    return null;
  }

  static Future<void> insertUser(UserModel user) async {
    final db = await DatabaseConfig.database;
    await db.insert(
      DatabaseTables.users,
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<void> updateUser({required String uid, required UserModel user}) async {
    final db = await DatabaseConfig.database;
    await db.update(
      DatabaseTables.users,
      user.toMap(),
      where: 'uid = ?',
      whereArgs: [uid],
    );
  }

}
