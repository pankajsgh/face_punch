
import 'package:face_punch/core/database/database_config.dart';
import 'package:face_punch/core/database/database_tables.dart';
import 'package:face_punch/ui/main/model/dashboard_model.dart';
import 'package:face_punch/ui/main/model/employee_photo_value_model.dart';
import 'package:sqflite/sqflite.dart';

class DashboardRepository {
  // GET DASHBOARD
  static Future<DashboardModel?> getDashboard(String id) async {
    final db = await DatabaseConfig.database;

    List<Map<String, dynamic>> users = [];
    if (id.isNotEmpty) {
      users = await db.query(
        DatabaseTables.users,
        where: 'uid = ? OR id = ? OR mobile = ?',
        whereArgs: [id, id, id],
        limit: 1,
      );
    }

    if (users.isEmpty) {
      users = await db.query(
        DatabaseTables.users,
        limit: 1,
      );
    }

    if (users.isEmpty) {
      return DashboardModel(
        error: false,
        code: 201,
        msg: 'User not found',
        id: '',
        name: '',
        image: '',
        status: '',
        appVersion: '',
        companyList: [],
      );
    }

    final user = users.first;
    print("this is godd44");
    print(user);

    // Get companies belonging to this admin (or all companies if user matches)
    final companies = await db.query(
      DatabaseTables.companies,
      where: 'user_id = ? OR user_id = ?',
      whereArgs: [user['id'], user['uid']],
    );

    // If companies list is empty for this user ID, fetch all active companies
    final effectiveCompanies = companies.isNotEmpty
        ? companies
        : await db.query(DatabaseTables.companies);

    final companyList = effectiveCompanies.map((company) {
      return CompanyItem(
        cid: company['company_id']?.toString() ?? '',
        company: company['company_name']?.toString() ?? '',
      );
    }).toList();

    return DashboardModel(
      code: 200,
      error: false,
      msg: 'Dashboard data found',
      id: user['uid']?.toString() ?? user['id']?.toString() ?? '',
      name: user['name']?.toString() ?? '',
      image: '',
      status: 'Active',
      appVersion: '',
      companyList: companyList,
    );
  }

  // INSERT MAIN ADMIN
  static Future<int> insertAdmin(Map<String, dynamic> data) async {
    final db = await DatabaseConfig.database;

    return db.insert(
      DatabaseTables.users,
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // INSERT COMPANY
  static Future<int> insertCompany({
    required String companyId,
    required int userId,
    required String companyName,
    String status = 'Active',
  }) async {
    final db = await DatabaseConfig.database;

    return db.insert(
      DatabaseTables.companies,
      {
        'company_id': companyId,
        'user_id': userId,
        'company_name': companyName,
        'status': status,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // UPDATE MAIN ADMIN
  static Future<int> updateAdmin({
    required String uid,
    required Map<String, dynamic> data,
  }) async {
    final db = await DatabaseConfig.database;

    return db.update(
      DatabaseTables.users,
      data,
      where: 'uid = ?',
      whereArgs: [uid],
    );
  }

  // DELETE ADMIN
  static Future<int> deleteAdmin(String uid) async {
    final db = await DatabaseConfig.database;

    return db.delete(
      DatabaseTables.users,
      where: 'uid = ?',
      whereArgs: [uid],
    );
  }

  // DELETE COMPANY
  static Future<int> deleteCompany(String companyId) async {
    final db = await DatabaseConfig.database;

    return db.delete(
      DatabaseTables.companies,
      where: 'company_id = ?',
      whereArgs: [companyId],
    );
  }

  // CHECK ADMIN EXISTS
  static Future<bool> isAdminExists(String uid) async {
    final db = await DatabaseConfig.database;

    final result = await db.query(
      DatabaseTables.users,
      columns: ['id'],
      where: 'uid = ?',
      whereArgs: [uid],
      limit: 1,
    );

    return result.isNotEmpty;
  }
}
