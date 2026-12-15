
import 'package:face_punch/core/database/database_config.dart';
import 'package:face_punch/core/database/database_tables.dart';
import 'package:sqflite/sqflite.dart';

class AttendanceResult {
  final int id;
  final String attType;
  final String time;
  final String employeeCode;
  final String photoPath;
  final String checkIn;
  final String checkOut;

  const AttendanceResult({
    required this.id,
    required this.attType,
    required this.time,
    required this.employeeCode,
    required this.photoPath,
    required this.checkIn,
    required this.checkOut,
  });
}

class AttendanceLocalStorage {
  // First punch = IN (Check-in).
  // Subsequent punches = OUT (Check-out or update existing Check-out time).
  static Future<AttendanceResult> markAttendance({
    required int employeeId,
    required String employeeName,
    required String designation,
    required String photoPath,
    required String markedBy,
  }) async {
    final db = await DatabaseConfig.database;

    final now = DateTime.now();
    final date = _formatDate(now);
    final time = _formatTime(now);

    return db.transaction((txn) async {
      // 1. Check employee exists.
      final employees = await txn.query(
        DatabaseTables.employees,
        columns: ['id', 'name', 'designation', 'empl_Code'],
        where: 'id = ?',
        whereArgs: [employeeId],
        limit: 1,
      );

      if (employees.isEmpty) {
        throw Exception('Employee not found.');
      }

      final employee = employees.first;

      final employeeCode = employee['empl_Code']?.toString() ?? '';
      final name = employee['name']?.toString() ?? employeeName;
      final employeeDesignation = employee['designation']?.toString() ?? designation;

      // 2. Check today's attendance record.
      final existing = await txn.query(
        DatabaseTables.attendance,
        where: 'employee_id = ? AND date = ?',
        whereArgs: [employeeId, date],
        limit: 1,
      );

      // 3. First punch: Check-in.
      if (existing.isEmpty) {
        final id = await txn.insert(
          DatabaseTables.attendance,
          {
            'employee_id': employeeId,
            'employee_name': name,
            'designation': employeeDesignation,
            'date': date,
            'status': 'Present',
            'check_in_time': time,
            'check_in_photo': photoPath,
            'check_in_by': markedBy,
          },
          conflictAlgorithm: ConflictAlgorithm.abort,
        );

        return AttendanceResult(
          id: id,
          attType: 'IN',
          time: time,
          employeeCode: employeeCode,
          photoPath: photoPath,
          checkIn: time,
          checkOut: '',
        );
      }

      // 4. Subsequent punch(es): Check-out or update latest check-out.
      final attendance = existing.first;
      final id = attendance['id'] as int;

      // Preserve original check-in time.
      final checkInTime = attendance['check_in_time']?.toString() ?? '';

      await txn.update(
        DatabaseTables.attendance,
        {
          'check_out_time': time,
          'check_out_photo': photoPath,
          'check_out_by': markedBy,
        },
        where: 'id = ?',
        whereArgs: [id],
      );

      return AttendanceResult(
        id: id,
        attType: 'OUT',
        time: time,
        employeeCode: employeeCode,
        photoPath: photoPath,
        checkIn: checkInTime,
        checkOut: time,
      );
    });
  }

  // Get today's attendance for an employee.
  static Future<Map<String, Object?>?> getTodayAttendance(
    int employeeId,
  ) async {
    final db = await DatabaseConfig.database;

    final result = await db.query(
      DatabaseTables.attendance,
      where: 'employee_id = ? AND date = ?',
      whereArgs: [
        employeeId,
        _formatDate(DateTime.now()),
      ],
      limit: 1,
    );

    return result.isEmpty ? null : result.first;
  }

  static String _formatDate(DateTime date) {
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  static String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}:'
        '${date.second.toString().padLeft(2, '0')}';
  }
}
