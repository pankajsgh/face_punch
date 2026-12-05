import 'package:face_punch/core/database/database_config.dart';
import 'package:face_punch/core/database/database_tables.dart';
import 'package:face_punch/core/models/attendance_model.dart';
import 'package:sqflite/sqflite.dart';

class AttendanceRepository {
  static Future<List<AttendanceModel>> getAllAttendance() async {
    final db = await DatabaseConfig.database;
    final res = await db.query(DatabaseTables.attendance, orderBy: 'id DESC');
    return res.map((e) => AttendanceModel.fromMap(e)).toList();
  }


  static Future<bool> markAttendance(AttendanceModel attendance) async {
    final db = await DatabaseConfig.database;

    final existing = await db.query(
      DatabaseTables.attendance,
      where: 'employee_id = ? AND date = ?',
      whereArgs: [attendance.employeeId, attendance.date],
      limit: 1,
    );

    if (existing.isNotEmpty) {
      return false; // Attendance already marked
    }

    await db.insert(
      DatabaseTables.attendance,
      attendance.toMap(),
    );

    return true; // Attendance marked successfully
  }

}
