
import 'package:flutter/material.dart';

import 'package:face_punch/core/database/repositories/dashboard_repositery.dart';
import 'package:face_punch/core/database/repositories/employee_repository.dart';
import 'package:face_punch/core/ulitls/utility.dart';
import 'package:face_punch/core/vars/global_vars.dart';
import 'package:face_punch/core/widget/toast.dart';

import 'package:face_punch/ui/main/model/dashboard_model.dart';
import 'package:face_punch/ui/main/model/employee_photo_value_model.dart';
import 'package:face_punch/ui/main/ui/dashboard_camera_view.dart';

class DashboardCompanyController extends ChangeNotifier {
  DashboardModel? dashboardModel;

  bool isLoading = false;
  bool isSelectingCompany = false;
  String errorMessage = '';

  bool _isDisposed = false;

  void _notify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  // Fetch Dashboard / Company List
  Future<void> getDashboardData() async {
    if (isLoading) return;

    isLoading = true;
    errorMessage = '';
    _notify();

    try {
      final result = await DashboardRepository.getDashboard(
        GlobalVars.userId,
      );

      if (result == null) {
        dashboardModel = null;
        errorMessage = 'Unable to load dashboard data';
      } else if (result.companyList.isEmpty) {
        dashboardModel = result;
        errorMessage = 'No Companies Listed';
      } else {
        dashboardModel = result;
        errorMessage = '';
      }
    } catch (e) {
      dashboardModel = null;
      errorMessage = 'Something went wrong. Please try again.';
      printLog('Dashboard API Error: $e');
    } finally {
      isLoading = false;
      _notify();
    }
  }

  // Select Company and Load Enrolled Employees
  Future<void> selectCompany(
    CompanyItem company,
    BuildContext context,
  ) async {
    if (isSelectingCompany) return;

    isSelectingCompany = true;
    _notify();

    try {
      GlobalVars.company = company;

      final employees = await EmployeeRepository.getAllEmployees(
        companyId: company.cid,
      );

      if (!context.mounted) return;

      // Get employees having face embeddings
      final photoItems = employees
          .where(
            (employee) =>
                employee.photoValue != null &&
                employee.photoValue!.isNotEmpty,
          )
          .map(
            (employee) => EmployeePhotoValItem(
              empId: employee.id.toString(),
              name: employee.name,
              photoValue: employee.photoValue!,
            ),
          )
          .toList();

      if (photoItems.isEmpty) {
        Toast.show(
          message: 'No enrolled employees found for ${company.company}.',
          type: ToastType.warning,
        );
        return;
      }

      // Open camera screen
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DashboardCameraView(
            isManual: false,
            employeeList: photoItems,
            title: GlobalVars.company.company,
          ),
        ),
      );
    } catch (e) {
      Toast.show(
        message: 'Unable to load employees. Please try again.',
        type: ToastType.error,
      );
      printLog('Company Selection Error: $e');
    } finally {
      isSelectingCompany = false;
      _notify();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
