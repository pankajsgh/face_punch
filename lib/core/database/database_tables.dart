
class DatabaseTables {
  static const String users = 'users';
  static const String login = 'login';
  static const String companies = 'companies';
  static const String employees = 'employees';
  static const String attendance = 'attendance';

  // MAIN ADMIN
  static const String createUsersTable = '''
    CREATE TABLE IF NOT EXISTS $users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      mobile TEXT UNIQUE,
      name TEXT,
      email TEXT,
      org_name TEXT,
      address TEXT,
      city TEXT,
      pincode TEXT,
      uid TEXT UNIQUE
    )
  ''';

  // LOGIN
  static const String createLoginTable = '''
    CREATE TABLE IF NOT EXISTS $login (
      mobile TEXT PRIMARY KEY,
      uid TEXT,
      otp TEXT,
      device_id TEXT
    )
  ''';

  // COMPANIES
  static const String createCompaniesTable = '''
    CREATE TABLE IF NOT EXISTS $companies (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      company_id TEXT UNIQUE,
      user_id INTEGER,
      company_name TEXT,
      status TEXT,
      FOREIGN KEY (user_id) REFERENCES $users(id)
    )
  ''';

  // EMPLOYEES
  static const String createEmployeesTable = '''
    CREATE TABLE IF NOT EXISTS $employees (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT,
      company_id TEXT,
      mobile TEXT UNIQUE,
      department TEXT,
      designation TEXT,
      empl_Code TEXT,
      photo TEXT,
      photo_value TEXT,
      status TEXT,
      FOREIGN KEY (company_id) REFERENCES $companies(company_id)
    )
  ''';

  // ATTENDANCE
  static const String createAttendanceTable = '''
    CREATE TABLE IF NOT EXISTS $attendance (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      employee_id INTEGER,
      employee_name TEXT,
      designation TEXT,
      date TEXT,
      status TEXT,
      check_in_time TEXT,
      check_out_time TEXT,
      check_in_photo TEXT,
      check_out_photo TEXT,
      check_in_by TEXT,
      check_out_by TEXT,
      FOREIGN KEY (employee_id) REFERENCES $employees(id)
    )
  ''';
}
