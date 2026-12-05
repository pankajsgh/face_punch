class DatabaseTables {
  static const String users = 'users';
  static const String login = 'login';
  static const String employees = 'employees';
  static const String attendance = 'attendance';

  static const String createUsersTable = '''
    CREATE TABLE $users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      mobile TEXT UNIQUE,
      name TEXT,
      email TEXT,
      org_name TEXT,
      address TEXT,
      city TEXT,
      pincode TEXT,
      uid TEXT,
      subuid TEXT
    )
  ''';

  static const String createLoginTable = '''
    CREATE TABLE $login (
      mobile TEXT PRIMARY KEY,
      uid TEXT,
      otp TEXT,
      device_id TEXT
    )
  ''';


  static const String createEmployeesTable = '''
    CREATE TABLE $employees (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT,
      mobile TEXT UNIQUE,
      department TEXT,
      designation TEXT
    )
  ''';

  static const String createAttendanceTable = '''
    CREATE TABLE $attendance (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      employee_id INTEGER,
      employee_name TEXT,
      date TEXT,
      status TEXT,
      check_in_time TEXT
    )
  ''';
}
