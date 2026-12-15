import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:face_punch/core/session/session_manager.dart';
import 'package:face_punch/core/vars/global_vars.dart';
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
      version: 2,
      onCreate: (db, version) async {
        await _createTables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await _createTables(db);
      },
      onOpen: (db) async {
        await _createTables(db);
      },
    );
  }

  static Future<void> _createTables(Database db) async {
    await db.execute(DatabaseTables.createUsersTable);
    await db.execute(DatabaseTables.createLoginTable);
    await db.execute(DatabaseTables.createCompaniesTable);
    await db.execute(DatabaseTables.createEmployeesTable);
    await db.execute(DatabaseTables.createAttendanceTable);
  }

  static Future<void> insertDummyData() async {
    final db = await database;

    // 1. USER & LOGIN
    final existingUsers = await db.query(DatabaseTables.users, limit: 1);
    int userId = 1;

    if (existingUsers.isEmpty) {
      userId = await db.insert(
        DatabaseTables.users,
        {
          'mobile': '8882695664',
          'name': 'Admin User',
          'email': 'admin@gmail.com',
          'org_name': 'Face Punch Technologies',
          'address': 'Noida',
          'city': 'Noida',
          'pincode': '201301',
          'uid': 'USER001',
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      await db.insert(
        DatabaseTables.login,
        {
          'mobile': '8882695664',
          'uid': 'USER001',
          'otp': '123456',
          'device_id': 'DEVICE001',
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } else {
      userId = existingUsers.first['id'] as int? ?? 1;
    }

    // 2. COMPANIES
    final existingCompanies = await db.query(DatabaseTables.companies, limit: 1);
    if (existingCompanies.isEmpty) {
      await db.insert(
        DatabaseTables.companies,
        {
          'company_id': 'COMP001',
          'user_id': userId,
          'company_name': 'Face Punch Technologies',
          'status': 'Active',
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      await db.insert(
        DatabaseTables.companies,
        {
          'company_id': 'COMP002',
          'user_id': userId,
          'company_name': 'Ayon Developer Pvt Ltd',
          'status': 'Active',
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    // 3. EMPLOYEES
    final existingEmployees = await db.query(DatabaseTables.employees, limit: 1);

    if (existingEmployees.isEmpty) {
      final employees = [
        {
          'name': 'Rahul Sharma',
          'company_id': 'COMP001',
          'mobile': '9876543211',
          'department': 'Development',
          'designation': 'Flutter Developer',
          'empl_Code': 'EMP001',
          'photo': '',
          'photo_value': '',
          'status': 'Active',
        },
        {
          'name': 'Amit Verma',
          'company_id': 'COMP001',
          'mobile': '9876543212',
          'department': 'Development',
          'designation': 'Backend Developer',
          'empl_Code': 'EMP002',
          'photo': '',
          'photo_value': '',
          'status': 'Active',
        },
        {
          'name': 'Priya Singh',
          'company_id': 'COMP002',
          'mobile': '9876543213',
          'department': 'HR',
          'designation': 'HR Manager',
          'empl_Code': 'EMP003',
          'photo': '',
          'photo_value': '',
          'status': 'Active',
        },
        {
          'name': 'Vikas Kumar',
          'company_id': 'COMP002',
          'mobile': '9876543214',
          'department': 'Accounts',
          'designation': 'Accountant',
          'empl_Code': 'EMP004',
          'photo': '',
          'photo_value': '',
          'status': 'Active',
        },
        {
          'name': 'Neha Gupta',
          'company_id': 'COMP001',
          'mobile': '9876543215',
          'department': 'Development',
          'designation': 'UI/UX Designer',
          'empl_Code': 'EMP005',
          'photo': '',
          'photo_value': '',
          'status': 'Active',
        },
        {
          'name': 'Rohit Mehta',
          'company_id': 'COMP001',
          'mobile': '9876543216',
          'department': 'Development',
          'designation': 'Senior Flutter Developer',
          'empl_Code': 'EMP006',
          'photo': '',
          'photo_value': '',
          'status': 'Active',
        },
        {
          'name': 'Anjali Sharma',
          'company_id': 'COMP002',
          'mobile': '9876543217',
          'department': 'HR',
          'designation': 'HR Executive',
          'empl_Code': 'EMP007',
          'photo': '',
          'photo_value': '',
          'status': 'Active',
        },
        {
          'name': 'Karan Malhotra',
          'company_id': 'COMP001',
          'mobile': '9876543218',
          'department': 'Development',
          'designation': 'QA Engineer',
          'empl_Code': 'EMP008',
          'photo': '',
          'photo_value': '',
          'status': 'Active',
        },
        {
          'name': 'Sneha Kapoor',
          'company_id': 'COMP002',
          'mobile': '9876543219',
          'department': 'Marketing',
          'designation': 'Marketing Manager',
          'empl_Code': 'EMP009',
          'photo': '',
          'photo_value': '',
          'status': 'Active',
        },
        {
          'name': 'Arjun Singh',
          'company_id': 'COMP001',
          'mobile': '9876543220',
          'department': 'Development',
          'designation': 'Java Developer',
          'empl_Code': 'EMP010',
          'photo': '',
          'photo_value': '',
          'status': 'Active',
        },
        {
          'name': 'Pooja Verma',
          'company_id': 'COMP002',
          'mobile': '9876543221',
          'department': 'Accounts',
          'designation': 'Finance Executive',
          'empl_Code': 'EMP011',
          'photo': '',
          'photo_value': '',
          'status': 'Active',
        },
        {
          'name': 'Saurabh Jain',
          'company_id': 'COMP001',
          'mobile': '9876543222',
          'department': 'Development',
          'designation': 'Team Lead',
          'empl_Code': 'EMP012',
          'photo': '',
          'photo_value': '',
          'status': 'Active',
        },
      ];

      final employeeIds = <String, int>{};

      for (final employee in employees) {
        final id = await db.insert(
          DatabaseTables.employees,
          employee,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        employeeIds[employee['empl_Code'] as String] = id;
      }

      // 4. ATTENDANCE DUMMY DATA
      final now = DateTime.now();

      String formatDate(DateTime date) {
        return '${date.year}-'
            '${date.month.toString().padLeft(2, '0')}-'
            '${date.day.toString().padLeft(2, '0')}';
      }

      final attendanceData = [
        {
          'code': 'EMP001',
          'name': 'Rahul Sharma',
          'designation': 'Flutter Developer',
          'status': 'Present',
          'in': '09:15:00',
          'out': '18:00:00',
        },
        {
          'code': 'EMP002',
          'name': 'Amit Verma',
          'designation': 'Backend Developer',
          'status': 'Present',
          'in': '09:30:00',
          'out': null,
        },
        {
          'code': 'EMP003',
          'name': 'Priya Singh',
          'designation': 'HR Manager',
          'status': 'Late',
          'in': '10:15:00',
          'out': '18:10:00',
        },
        {
          'code': 'EMP004',
          'name': 'Vikas Kumar',
          'designation': 'Accountant',
          'status': 'Absent',
          'in': null,
          'out': null,
        },
        {
          'code': 'EMP005',
          'name': 'Neha Gupta',
          'designation': 'UI/UX Designer',
          'status': 'Present',
          'in': '09:05:00',
          'out': '18:20:00',
        },
        {
          'code': 'EMP006',
          'name': 'Rohit Mehta',
          'designation': 'Senior Flutter Developer',
          'status': 'Late',
          'in': '10:05:00',
          'out': null,
        },
        {
          'code': 'EMP007',
          'name': 'Anjali Sharma',
          'designation': 'HR Executive',
          'status': 'Present',
          'in': '09:20:00',
          'out': '17:55:00',
        },
        {
          'code': 'EMP008',
          'name': 'Karan Malhotra',
          'designation': 'QA Engineer',
          'status': 'Absent',
          'in': null,
          'out': null,
        },
        {
          'code': 'EMP009',
          'name': 'Sneha Kapoor',
          'designation': 'Marketing Manager',
          'status': 'Present',
          'in': '09:45:00',
          'out': '18:15:00',
        },
        {
          'code': 'EMP010',
          'name': 'Arjun Singh',
          'designation': 'Java Developer',
          'status': 'Present',
          'in': '09:10:00',
          'out': null,
        },
        {
          'code': 'EMP011',
          'name': 'Pooja Verma',
          'designation': 'Finance Executive',
          'status': 'Late',
          'in': '10:30:00',
          'out': '18:00:00',
        },
        {
          'code': 'EMP012',
          'name': 'Saurabh Jain',
          'designation': 'Team Lead',
          'status': 'Present',
          'in': '08:55:00',
          'out': '18:30:00',
        },
      ];

      // Generate attendance for last 7 days
      for (int day = 0; day < 7; day++) {
        final attendanceDate = now.subtract(Duration(days: day));

        // Skip Sunday
        if (attendanceDate.weekday == DateTime.sunday) {
          continue;
        }

        for (final attendance in attendanceData) {
          String status = attendance['status'] as String;
          String? checkIn = attendance['in'] as String?;
          String? checkOut = attendance['out'] as String?;

          if (day > 0) {
            if (attendance['code'] == 'EMP004' ||
                attendance['code'] == 'EMP008') {
              status = day % 2 == 0 ? 'Present' : 'Absent';
              checkIn = status == 'Present' ? '09:30:00' : null;
              checkOut = status == 'Present' ? '18:00:00' : null;
            } else {
              status = day % 3 == 0 ? 'Late' : 'Present';
              checkIn = status == 'Late' ? '10:15:00' : '09:20:00';
              checkOut = '18:00:00';
            }
          }

          await db.insert(
            DatabaseTables.attendance,
            {
              'employee_id': employeeIds[attendance['code']] ?? 1,
              'employee_name': attendance['name'],
              'designation': attendance['designation'],
              'date': formatDate(attendanceDate),
              'status': status,
              'check_in_time': checkIn,
              'check_out_time': checkOut,
              'check_in_photo': '',
              'check_out_photo': '',
              'check_in_by': checkIn != null ? 'USER001' : null,
              'check_out_by': checkOut != null ? 'USER001' : null,
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }
    }

    // 5. SESSION INITIALIZATION
    final currentLoginId = await SessionManager.getLoginId();
    if (currentLoginId.isEmpty) {
      await SessionManager.setLoginId(
        userId: 'USER001',
        roleId: 'Admin',
        accessKey: '',
        name: 'Admin User',
      );
      GlobalVars.userId = 'USER001';
      GlobalVars.userName = 'Admin User';
      GlobalVars.roleId = 'Admin';
    }
  }

  static Future<void> clearAllData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(DatabaseTables.users);
      await txn.delete(DatabaseTables.login);
      await txn.delete(DatabaseTables.employees);
      await txn.delete(DatabaseTables.companies);
      await txn.delete(DatabaseTables.attendance);
    });
  }
}
