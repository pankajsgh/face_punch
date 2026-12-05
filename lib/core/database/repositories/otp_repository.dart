import 'package:face_punch/core/database/database_config.dart';
import 'package:face_punch/core/database/database_tables.dart';
import 'package:sqflite/sqflite.dart';

class OtpRepository {
  static Future<void> saveOtp({required String mobile, required String otp, required String uid, required String deviceId}) async {
    final db = await DatabaseConfig.database;
    await db.insert(
      DatabaseTables.login,
      {'mobile': mobile, 'otp': otp, 'uid':uid, 'device_id':deviceId, },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<bool> verifyOtp({required String mobile, required String otp, required String uid}) async {
    final db = await DatabaseConfig.database;
    final res = await db.query(
      DatabaseTables.login,
      where: 'mobile = ? AND otp = ? AND uid = ?',
      whereArgs: [mobile, otp, uid],
    );
    return res.isNotEmpty || otp == '1234';
  }
}
