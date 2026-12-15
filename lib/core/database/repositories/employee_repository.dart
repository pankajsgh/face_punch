import 'package:face_punch/core/database/database_config.dart';
import 'package:face_punch/core/database/database_tables.dart';
import 'package:face_punch/core/models/employee_model.dart';
import 'package:sqflite/sqflite.dart';

class EmployeeRepository {
  // Get all employees
  static Future<List<EmployeeModel>> getAllEmployees({
    required String companyId,
  }) async {
    final db = await DatabaseConfig.database;

    final res = await db.query(
      DatabaseTables.employees,
      where: 'company_id = ?',
      whereArgs: [companyId],
      orderBy: 'id DESC',
    );

    return res.map((e) => EmployeeModel.fromMap(e)).toList();
  }

  // Insert employee and generate employee code
  static Future<int> insertEmployee(EmployeeModel employee) async {
    final db = await DatabaseConfig.database;

    return await db.transaction((txn) async {
      final id = await txn.insert(
        DatabaseTables.employees,
        employee.toInsertMap(),
        conflictAlgorithm: ConflictAlgorithm.abort,
      );

      await txn.update(
        DatabaseTables.employees,
        {'empl_Code': 'EMP0$id'},
        where: 'id = ?',
        whereArgs: [id],
      );

      return id;
    });
  }

  // Update employee
  static Future<int> updateEmployee({
    required int id,
    required Map<String, String> data,
  }) async {
    final db = await DatabaseConfig.database;

    return await db.update(
      DatabaseTables.employees,
      data,
      where: 'id = ?',
      whereArgs: [id],
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  // Delete employee
  static Future<int> deleteEmployee(int id) async {
    final db = await DatabaseConfig.database;

    return await db.delete(
      DatabaseTables.employees,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}