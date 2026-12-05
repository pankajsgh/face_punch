import 'package:face_punch/core/database/database_config.dart';
import 'package:face_punch/core/database/database_tables.dart';
import 'package:face_punch/core/models/employee_model.dart';
import 'package:sqflite/sqflite.dart';

class EmployeeRepository {
  static Future<List<EmployeeModel>> getAllEmployees() async {
    final db = await DatabaseConfig.database;
    final res = await db.query(DatabaseTables.employees, orderBy: 'id DESC');
    return res.map((e) => EmployeeModel.fromMap(e)).toList();
  }

  static Future<void> insertEmployee(EmployeeModel employee) async {
    final db = await DatabaseConfig.database;
    await db.insert(
      DatabaseTables.employees,
      employee.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<void> deleteEmployee(int id) async {
    final db = await DatabaseConfig.database;
    await db.delete(
      DatabaseTables.employees,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
