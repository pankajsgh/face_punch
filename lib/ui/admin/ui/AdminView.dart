import 'package:face_punch/core/ulitls/utility.dart';
import 'package:face_punch/core/vars/global_vars.dart';
import 'package:face_punch/core/widget/toast.dart';
import 'package:face_punch/ui/admin/ui/logs_view.dart';
import 'package:face_punch/ui/admin/ui/staff_screen.dart';
import 'package:face_punch/ui/dashboard/presentaion/add_employee_dialog.dart';
import 'package:face_punch/ui/dashboard/presentaion/dashboard.dart';
import 'package:face_punch/ui/dashboard/presentaion/profile_page.dart';
import 'package:flutter/material.dart';

class AdminView extends StatefulWidget {
  const AdminView({super.key});

  @override
  State<AdminView> createState() => _AdminViewState();
}

class _AdminViewState extends State<AdminView>{
  int screenIndex = 0;

  @override
  void initState() {
    super.initState();
  }


  // ---------------------------------------------------------------------------
  // ADD EMPLOYEE
  // ---------------------------------------------------------------------------

  Future<void> addEmployee() async {
    var selectedCompanyId = GlobalVars.company.cid;

    if (selectedCompanyId.isEmpty) {
      showMessage(
        'Select Company first',
        type: ToastType.error,
      );
      return;
    }

    final added = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AddEmployeeDialog(
          companyId: selectedCompanyId,
        );
      },
    );
    if (added == true && mounted) {
      // await controller.loadDashboardData();
    }
  }


  @override
  Widget build(BuildContext context) {
    final isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom < 10;

    return  Scaffold(
      resizeToAvoidBottomInset: true,

      body: StaffScreen(),


      floatingActionButton:

      FloatingActionButton.extended(
        heroTag: 'add_staff',
        onPressed: addEmployee,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 2,
        icon: const Icon(
          Icons.person_add_alt_1_rounded,
          size: 19,
        ),
        label: Text(
          'Add Staff',
          style: appTextStyle(
            size: 12,
            weight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}




class BottomBarClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    double w = size.width;
    double h = size.height;

    double curveHeight = 12;
    double fabRadius = 46;

    Path p = Path();
    p.lineTo((w / 2) - fabRadius - 30, 0);

    // curve left
    p.quadraticBezierTo(
      w / 2 - fabRadius,
      0,
      w / 2 - fabRadius,
      curveHeight,
    );

    // round center circle
    p.arcToPoint(
      Offset(w / 2 + fabRadius, curveHeight),
      radius: Radius.circular(50),
      clockwise: false,
    );

    // curve right
    p.quadraticBezierTo(
      w / 2 + fabRadius,
      0,
      (w / 2) + fabRadius + 30,
      0,
    );

    p.lineTo(w, 0);
    p.lineTo(w, h);
    p.lineTo(0, h);
    p.close();
    return p;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => true;
}
