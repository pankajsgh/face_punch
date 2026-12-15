import 'package:face_punch/core/database/repositories/attendance_repository.dart';
import 'package:face_punch/core/database/repositories/employee_repository.dart';
import 'package:face_punch/core/models/attendance_model.dart';
import 'package:face_punch/core/models/employee_model.dart';
import 'package:face_punch/core/models/user_model.dart';
import 'package:face_punch/core/network/local_database_service.dart';
import 'package:face_punch/core/session/session_manager.dart';
import 'package:face_punch/core/vars/global_vars.dart';
import 'package:flutter/foundation.dart';

class DashboardController extends ChangeNotifier {
  UserModel? userModel;
  List<EmployeeModel> employees = [];
  List<AttendanceModel> attendanceList = [];

  bool isOffline = GlobalVars.isOffline;
  bool isLoading = false;

  Future<void> loadDashboardData() async {
    isLoading = true;
    notifyListeners();

    if (GlobalVars.userId.isEmpty) {
      GlobalVars.userId = await SessionManager.getLoginId();
    }
    if (GlobalVars.userName.isEmpty) {
      GlobalVars.userName = await SessionManager.getName();
    }
    if (GlobalVars.roleId.isEmpty) {
      GlobalVars.roleId = await SessionManager.getRoleId();
    }

    if (GlobalVars.userId.isNotEmpty) {
      userModel = await LocalDatabaseService.getUserModelByUid(GlobalVars.userId);
      if (userModel != null) {
        GlobalVars.userName = userModel!.name;
      }
    }

    employees = await EmployeeRepository.getAllEmployees(companyId: GlobalVars.company.cid);
    attendanceList = await AttendanceRepository.getAllAttendance();

    isOffline = GlobalVars.isOffline;
    isLoading = false;
    notifyListeners();

  }

  void update(){
    notifyListeners();
  }

  Future<void> markEmployeeAttendance({
    required EmployeeModel employee,
    required String status,
  }) async {
    final now = DateTime.now();
    final timeStr = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";
    final dateStr = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

    final record = AttendanceModel(
      employeeId: employee.id ?? 0,
      employeeName: employee.name,
      date: dateStr,
      status: status,
      checkInTime: timeStr,
    );

    final isMarked = await AttendanceRepository.markAttendance(record);
    if (isMarked) {
      print('Attendance marked successfully');
    } else {
      print('Attendance already marked for today');
    }
    await loadDashboardData();
  }

  void toggleOfflineMode(bool value) {
    GlobalVars.isOffline = value;
    isOffline = value;
    notifyListeners();
  }
}
