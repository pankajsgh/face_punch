import 'package:face_punch/core/database/database_config.dart';
import 'package:face_punch/core/database/database_tables.dart';
import 'package:face_punch/core/vars/global_vars.dart';
import 'package:sqflite/sqflite.dart';

class CompanyRepository {
  static Future<void> addCompany(String name) async {
    final db = await DatabaseConfig.database;

    final intId = int.tryParse(GlobalVars.userId) ?? -1;
    final users = await db.query(
      DatabaseTables.users,
      columns: ['id'],
      where: 'uid = ? OR id = ?',
      whereArgs: [GlobalVars.userId, intId],
      limit: 1,
    );

    if (users.isEmpty) {
      throw Exception('Admin not found');
    }

    final userId = users.first['id'] as int;

    final existing = await db.query(
      DatabaseTables.companies,
      columns: ['id'],
      where: 'user_id = ? AND LOWER(company_name) = LOWER(?)',
      whereArgs: [userId, name],
      limit: 1,
    );

    if (existing.isNotEmpty) {
      throw Exception('Company already exists');
    }

    final count = Sqflite.firstIntValue(
      await db.rawQuery(
        'SELECT COUNT(*) FROM ${DatabaseTables.companies}',
      ),
    ) ?? 0;

    final companyId = 'COMP${(count + 1).toString().padLeft(3, '0')}';

    await db.insert(
      DatabaseTables.companies,
      {
        'company_id': companyId,
        'user_id': userId,
        'company_name': name,
        'status': 'Active',
      },
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }
}
