import 'package:face_punch/ui/face_recognition/ai_face_detect.dart';
import 'package:face_punch/ui/main/model/employee_photo_value_model.dart';
import 'package:flutter/material.dart';

class DashboardCameraView extends StatelessWidget {
  final bool isManual;
  final List<EmployeePhotoValItem> employeeList;
  final String title;

  const DashboardCameraView({
    super.key,
    required this.isManual,
    required this.employeeList,
    required this.title
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      backgroundColor: const Color(0xFFF5F8F8),
      body: SafeArea(
        child: employeeList.isEmpty
            ? const Center(
          child: Text(
            'No Employee Enrolled',
            style: TextStyle(
              color: Colors.blue,
              fontSize: 16,
            ),
          ),
        )
            : isManual
            ? const SizedBox.shrink()
            : AiDetectorExample(
          employeePhotoValList: employeeList,
        ),
      ),
    );
  }
}