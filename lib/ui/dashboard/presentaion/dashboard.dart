
import 'package:face_punch/core/constants/app_images.dart';
import 'package:face_punch/core/models/attendance_model.dart';
import 'package:face_punch/ui/dashboard/data/controller/dashboard_controller.dart';
import 'package:face_punch/ui/dashboard/presentaion/add_employee_dialog.dart';
import 'package:face_punch/ui/dashboard/presentaion/profile_page.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const Color primaryColor = Color(0xff0F766E);
const Color darkColor = Color(0xff134E4A);
const Color backgroundColor = Color(0xffF5F8F8);
const Color presentColor = Color(0xff059669);
const Color absentColor = Color(0xffE11D48);
const Color mutedColor = Color(0xff64748B);
const Color borderColor = Color(0xffE8EEEE);

TextStyle appTextStyle({
  double size = 13,
  FontWeight weight = FontWeight.w500,
  Color color = darkColor,
}) {
  return GoogleFonts.montserrat(
    fontSize: size,
    fontWeight: weight,
    color: color,
  );
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late final DashboardController controller;
  final TextEditingController searchController = TextEditingController();

  String searchQuery = '';
  String selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    controller = DashboardController();
    controller.loadDashboardData();
  }

  @override
  void dispose() {
    searchController.dispose();
    controller.dispose();
    super.dispose();
  }

  AttendanceModel getAttendance(dynamic employee) {
    return controller.attendanceList.firstWhere(
          (a) => a.employeeId == employee.id,
      orElse: () => const AttendanceModel(
        employeeId: 0,
        employeeName: '',
        date: '',
        status: 'Unmarked',
        checkInTime: '',
      ),
    );
  }

  List<dynamic> getFilteredEmployees() {
    return controller.employees.where((emp) {
      final query = searchQuery.toLowerCase().trim();

      final matchesSearch =
          emp.name.toLowerCase().contains(query) ||
              emp.department.toLowerCase().contains(query) ||
              emp.mobile.toLowerCase().contains(query);

      final status = getAttendance(emp).status;

      final matchesFilter = switch (selectedFilter) {
        'Present' => status == 'Present',
        'Absent' => status == 'Absent',
        'Unmarked' => status == 'Unmarked',
        _ => true,
      };

      return matchesSearch && matchesFilter;
    }).toList();
  }

  Future<void> addEmployee() async {
    final added = await showDialog<bool>(
      context: context,
      builder: (context) => const AddEmployeeDialog(),
    );

    if (added == true) {
      await controller.loadDashboardData();
    }
  }

  void openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProfilePage(controller: controller),
      ),
    );
  }

  void clearSearch() {
    searchController.clear();
    setState(() {
      searchQuery = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        toolbarHeight: 60,
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              controller.userModel!=null? controller.userModel?.orgName??  'Face Punch': 'Face Punch',
              style: appTextStyle(
                size: 18,
                weight: FontWeight.w600,
              ),
            ),
            Text(
              'Employee attendance',
              style: appTextStyle(
                size: 11,
                color: mutedColor,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: openProfile,
            icon: const Icon(
              Icons.account_circle_outlined,
              color: primaryColor,
              size: 25,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: addEmployee,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 2,
        icon: const Icon(Icons.person_add_alt_1_rounded, size: 19),
        label: Text(
          'Add Staff',
          style: appTextStyle(
            size: 12,
            weight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),

      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          if (controller.isLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: primaryColor,
              ),
            );
          }

          final total = controller.employees.length;

          final present = controller.attendanceList
              .where((a) => a.status == 'Present')
              .length;

          final absent = controller.attendanceList
              .where((a) => a.status == 'Absent')
              .length;

          final unmarked = (total - present - absent).clamp(0, total);

          final filteredEmployees = getFilteredEmployees();

          return RefreshIndicator(
            color: primaryColor,
            onRefresh: controller.loadDashboardData,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 13, 14, 85),
              children: [
                _buildWelcomeHeader(),

                const SizedBox(height: 14),

                // SUMMARY CARDS
                Row(
                  children: [
                    Expanded(
                      child: _SummaryCard(
                        title: 'Total Staff',
                        value: total,
                        icon: Icons.groups_outlined,
                        color: primaryColor,
                        background: const Color(0xffE8F5F3),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: _SummaryCard(
                        title: 'Present',
                        value: present,
                        icon: Icons.check_circle_outline_rounded,
                        color: presentColor,
                        background: const Color(0xffE8F7EF),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: _SummaryCard(
                        title: 'Absent',
                        value: absent,
                        icon: Icons.cancel_outlined,
                        color: absentColor,
                        background: const Color(0xffFFF0F1),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // ATTENDANCE OVERVIEW
                _AttendanceOverview(
                  total: total,
                  present: present,
                  absent: absent,
                  unmarked: unmarked,
                ),

                const SizedBox(height: 18),

                // STAFF DIRECTORY
                Row(
                  children: [
                    Text(
                      'Staff Directory',
                      style: appTextStyle(
                        size: 16,
                        weight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${filteredEmployees.length} employees',
                      style: appTextStyle(
                        size: 11,
                        color: mutedColor,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // SEARCH
                _SearchField(
                  controller: searchController,
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value;
                    });
                  },
                  onClear: clearSearch,
                  showClear: searchQuery.isNotEmpty,
                ),

                const SizedBox(height: 10),

                // FILTERS
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChip(
                        label: 'All',
                        count: total,
                        selected: selectedFilter == 'All',
                        onTap: () => setState(
                              () => selectedFilter = 'All',
                        ),
                      ),
                      _FilterChip(
                        label: 'Present',
                        count: present,
                        color: presentColor,
                        selected: selectedFilter == 'Present',
                        onTap: () => setState(
                              () => selectedFilter = 'Present',
                        ),
                      ),
                      _FilterChip(
                        label: 'Absent',
                        count: absent,
                        color: absentColor,
                        selected: selectedFilter == 'Absent',
                        onTap: () => setState(
                              () => selectedFilter = 'Absent',
                        ),
                      ),
                      _FilterChip(
                        label: 'Unmarked',
                        count: unmarked,
                        color: Colors.orange,
                        selected: selectedFilter == 'Unmarked',
                        onTap: () => setState(
                              () => selectedFilter = 'Unmarked',
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // EMPLOYEE LIST
                if (filteredEmployees.isEmpty)
                  _EmptyState(
                    isSearching: searchQuery.isNotEmpty ||
                        selectedFilter != 'All',
                  )
                else
                  ...filteredEmployees.map((emp) {
                    final attendance = getAttendance(emp);

                    return _EmployeeCard(
                      name: emp.name,
                      designation: emp.designation,
                      department: emp.department,
                      mobile: emp.mobile,
                      status: attendance.status,

                    );
                  }),
              ],
            ),
          );
        },
      ),
    );
  }


  Widget _buildWelcomeHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Good day!',
                  style: appTextStyle(
                    size: 19,
                    weight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Manage your team attendance easily.',
                  style: appTextStyle(
                    size: 11,
                    color: mutedColor,
                  ),
                ),

              ],
            ),
          ),
          Image.asset(AppImages.appLogo, height: 60,width: 60,),
        ],
      ),
    );
  }
}

// SUMMARY CARD

class _SummaryCard extends StatelessWidget {
  final String title;
  final int value;
  final IconData icon;
  final Color color;
  final Color background;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                height: 34,
                width: 34,
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 19, color: color),
              ),
              Text(
                '$value',
                style: appTextStyle(
                  size: 16,
                  weight: FontWeight.w700,
                  color: darkColor,
                ),
              ),
            ],
          ),

          const SizedBox(height: 3),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: appTextStyle(
              size: 11,
              weight: FontWeight.w500,
              color: mutedColor,
            ),
          ),
        ],
      ),
    );
  }
}
// ATTENDANCE OVERVIEW

class _AttendanceOverview extends StatelessWidget {
  final int total;
  final int present;
  final int absent;
  final int unmarked;

  const _AttendanceOverview({
    required this.total,
    required this.present,
    required this.absent,
    required this.unmarked,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = total == 0 ? 0.0 : present / total;
    final percentText = '${(percentage * 100).round()}%';

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Today's Attendance",
                      style: appTextStyle(
                        size: 13,
                        weight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '$present out of $total employees present',
                      style: appTextStyle(
                        size: 10,
                        color: mutedColor,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 55,
                width: 55,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: percentage,
                        strokeWidth: 5,
                        strokeCap: StrokeCap.round,
                        backgroundColor: const Color(0xffE8EEEE),
                        valueColor:
                        const AlwaysStoppedAnimation(presentColor),
                      ),
                    ),
                    Text(
                      percentText,
                      style: appTextStyle(
                        size: 12,
                        weight: FontWeight.w700,
                        color: presentColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: percentage,
              minHeight: 8,
              backgroundColor: const Color(0xffFCE4E8),
              valueColor:
              const AlwaysStoppedAnimation(presentColor),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _OverviewLabel(
                color: presentColor,
                label: 'Present',
                value: present,
              ),
              _OverviewLabel(
                color: absentColor,
                label: 'Absent',
                value: absent,
              ),
              _OverviewLabel(
                color: Colors.orange,
                label: 'Unmarked',
                value: unmarked,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
class _OverviewLabel extends StatelessWidget {
  final Color color;
  final String label;
  final int value;

  const _OverviewLabel({
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 7,
          width: 7,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          '$label $value',
          style: appTextStyle(
            size: 10,
            color: mutedColor,
          ),
        ),
      ],
    );
  }
}

// CONNECTION BADGE

class _ConnectionBadge extends StatelessWidget {
  final bool isOffline;

  const _ConnectionBadge({
    required this.isOffline,
  });

  @override
  Widget build(BuildContext context) {
    final color = isOffline ? Colors.orange.shade700 : presentColor;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 7, color: color),
          const SizedBox(width: 5),
          Text(
            isOffline ? 'Offline' : 'Live',
            style: appTextStyle(
              size: 11,
              weight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// SEARCH FIELD

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final bool showClear;

  const _SearchField({
    required this.controller,
    required this.onChanged,
    required this.onClear,
    required this.showClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: appTextStyle(size: 12),
        decoration: InputDecoration(
          prefixIcon: const Icon(
            Icons.search_rounded,
            size: 20,
            color: primaryColor,
          ),
          suffixIcon: showClear
              ? IconButton(
            onPressed: onClear,
            icon: const Icon(Icons.close, size: 17),
            padding: EdgeInsets.zero,
          )
              : null,
          hintText: 'Search employees...',
          hintStyle: appTextStyle(
            size: 11,
            color: Colors.grey.shade400,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}

// FILTER CHIP

class _FilterChip extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
    this.color = primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 7),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(
            horizontal: 11,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: selected ? color : Colors.white,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: selected ? color : borderColor,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: appTextStyle(
                  size: 11,
                  weight: FontWeight.w500,
                  color: selected ? Colors.white : mutedColor,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                '$count',
                style: appTextStyle(
                  size: 11,
                  weight: FontWeight.w600,
                  color: selected ? Colors.white : darkColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// EMPLOYEE CARD

class _EmployeeCard extends StatelessWidget {
  final String name;
  final String designation;
  final String department;
  final String mobile;
  final String status;

  const _EmployeeCard({
    required this.name,
    required this.designation,
    required this.department,
    required this.mobile,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isNotEmpty
        ? name.trim()[0].toUpperCase()
        : 'E';

    final statusColor = switch (status) {
      'Present' => presentColor,
      'Absent' => absentColor,
      _ => Colors.orange.shade700,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 13, 12, 11),
            child: Row(
              children: [
                Container(
                  height: 45,
                  width: 45,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        primaryColor.withValues(alpha: 0.15),
                        primaryColor.withValues(alpha: 0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Center(
                    child: Text(
                      initial,
                      style: appTextStyle(
                        size: 20,
                        weight: FontWeight.w700,
                        color: primaryColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: appTextStyle(
                          size: 13,
                          weight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$designation • $department',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: appTextStyle(
                          size: 10,
                          color: mutedColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.phone_outlined,
                            size: 12,
                            color: mutedColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            mobile,
                            style: appTextStyle(
                              size: 10,
                              color: mutedColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                _AttendanceBadge(status: status),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
// ATTENDANCE BADGE

class _AttendanceBadge extends StatelessWidget {
  final String status;

  const _AttendanceBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'Present' => presentColor,
      'Absent' => absentColor,
      _ => Colors.orange.shade700,
    };

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 6, color: color),
          const SizedBox(width: 5),
          Text(
            status,
            style: appTextStyle(
              size: 10,
              weight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
// ATTENDANCE BUTTON

class _AttendanceButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _AttendanceButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(
            horizontal: 11,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: selected ? color : color.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: selected ? color : color.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 14,
                color: selected ? Colors.white : color,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: appTextStyle(
                  size: 10,
                  weight: FontWeight.w600,
                  color: selected ? Colors.white : color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
// EMPTY STATE

class _EmptyState extends StatelessWidget {
  final bool isSearching;

  const _EmptyState({
    required this.isSearching,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 27,
        horizontal: 15,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.people_outline_rounded,
            size: 36,
            color: primaryColor,
          ),
          const SizedBox(height: 9),
          Text(
            isSearching ? 'No employees found' : 'No employees yet',
            style: appTextStyle(
              size: 14,
              weight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            isSearching
                ? 'Try another search or filter.'
                : 'Add your first employee to get started.',
            style: appTextStyle(
              size: 11,
              color: mutedColor,
            ),
          ),
        ],
      ),
    );
  }
}
