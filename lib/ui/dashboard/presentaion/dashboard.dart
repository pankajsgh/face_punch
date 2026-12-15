
import 'package:face_punch/core/constants/app_images.dart';
import 'package:face_punch/core/database/repositories/dashboard_repositery.dart';
import 'package:face_punch/core/models/attendance_model.dart';
import 'package:face_punch/core/theme/colors.dart';
import 'package:face_punch/core/ulitls/utility.dart';
import 'package:face_punch/core/vars/global_vars.dart';
import 'package:face_punch/core/widget/toast.dart';
import 'package:face_punch/ui/admin/ui/logs_view.dart';
import 'package:face_punch/ui/admin/ui/AdminView.dart';
import 'package:face_punch/ui/dashboard/data/controller/dashboard_controller.dart';
import 'package:face_punch/ui/dashboard/presentaion/comman_widget/add_compnay.dart';
import 'package:face_punch/ui/dashboard/presentaion/comman_widget/employee_card.dart';
import 'package:face_punch/ui/dashboard/presentaion/profile_page.dart';
import 'package:face_punch/ui/main/model/employee_photo_value_model.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const Color presentColor = Color(0xff059669);
const Color absentColor = Color(0xffE11D48);
const Color mutedColor = Color(0xff64748B);
const Color borderColor = Color(0xffE8EEEE);
const Color lightGreenColor = Color(0xffE8F5F3);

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

  List<CompanyItem> companyList = [];

  bool isCompanyLoading = true;

  String searchQuery = '';
  String selectedFilter = 'All';

  @override
  void initState() {
    super.initState();

    controller = DashboardController();
    _initializeDashboard();
  }

  @override
  void dispose() {
    searchController.dispose();
    controller.dispose();
    super.dispose();
  }

  // INITIALIZE DASHBOARD

  Future<void> _initializeDashboard() async {
    try {
      await controller.loadDashboardData();

      if (!mounted) return;

      await _loadCompanies();
    } catch (e) {
      debugPrint('Dashboard initialization error: $e');

      if (!mounted) return;

      setState(() => isCompanyLoading = false);
    }
  }

  // LOAD COMPANIES

  Future<void> _loadCompanies({bool showLoader = true}) async {
    if (showLoader && mounted) {
      setState(() => isCompanyLoading = true);
    }

    try {
      var dashboard = await DashboardRepository.getDashboard(
        GlobalVars.userId,
      );

      if (!mounted) return;

      if (dashboard != null && dashboard.companyList.isNotEmpty) {
        setState(() {
          companyList = dashboard.companyList;

          final selected = companyList.where(
            (c) => c.cid == GlobalVars.company.cid,
          );

          if (selected.isNotEmpty) {
            GlobalVars.company = selected.first;
          } else {
            GlobalVars.company = companyList.first;
          }

          isCompanyLoading = false;
        });
      } else {
        setState(() {
          companyList = [];
          isCompanyLoading = false;
        });
      }


    } catch (e) {
      debugPrint('Company loading error: $e');

      if (!mounted) return;

      setState(() => isCompanyLoading = false);
    }
  }
  // REFRESH DASHBOARD

  Future<void> _refreshDashboard() async {
    try {
      await controller.loadDashboardData();

      if (!mounted) return;

      await _loadCompanies(showLoader: false);
    } catch (e) {
      debugPrint('Dashboard refresh error: $e');
    }
  }

  // SELECTED COMPANY

  String get selectedCompanyName {
    if (GlobalVars.company.cid.isEmpty) {
      return 'Face Punch';
    }

    return GlobalVars.company.company;
  }

  void _onCompanyChanged(CompanyItem? company) {
    if (company == null) return;

    setState(() {
      GlobalVars.company = company;
      searchQuery = '';
      selectedFilter = 'All';
      searchController.clear();
    });
  }



  // ADD COMPANY

  Future<void> _addCompany() async {
    if (isCompanyLoading) return;

    if (companyList.length >= 4) {
      showMessage(
        'Maximum 4 companies can be added',
        type: ToastType.error,
      );
      return;
    }

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AddCompanyDialog(),
    );

    if (!mounted || result != true) return;

    await controller.loadDashboardData();

    if (!mounted) return;

    await _loadCompanies();

    if (!mounted) return;

    if (companyList.isNotEmpty) {
      final newCompany = companyList.last;

      setState(() {
        GlobalVars.company = newCompany;
        searchQuery = '';
        selectedFilter = 'All';
        searchController.clear();
      });
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Company added successfully'),
      ),
    );
  }

  // COMPANY EMPLOYEES

  List get _companyEmployees {
    final companyId = GlobalVars.company.cid;

    if (companyId.isEmpty) return [];

    return controller.employees
        .where((employee) => employee.companyId == companyId)
        .toList();
  }

  // PROFILE

  Future<void> _openProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfilePage(controller: controller),
      ),
    );

    if (!mounted) return;
  }

  // SETTINGS

  Future<void> _openSettings() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminView(),
      ),
    );

    if (!mounted) return;

    await _refreshDashboard();
  }

  // SEARCH

  void _onSearchChanged(String value) {
    setState(() => searchQuery = value.trim().toLowerCase());
  }

  void _clearSearch() {
    searchController.clear();

    setState(() => searchQuery = '');
  }

  // FILTER

  void _selectFilter(String filter) {
    setState(() => selectedFilter = filter);
  }

  // BUILD

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final isLoading = controller.isLoading || isCompanyLoading;

        return Scaffold(
          backgroundColor: backgroundColor,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            surfaceTintColor: Colors.transparent,
            toolbarHeight: 60,
            titleSpacing: 10,
            leadingWidth: 36,
            title: PopupMenuButton<CompanyItem>(
              enabled: companyList.isNotEmpty,
              tooltip: 'Select company',
              offset: const Offset(0, 45),
              color: Colors.white,
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: borderColor),
              ),
              onSelected: _onCompanyChanged,
              itemBuilder: (context) {
                return companyList.map((company) {
                  final isSelected = company.cid == GlobalVars.company.cid;

                  return PopupMenuItem<CompanyItem>(
                    value: company,
                    child: Row(
                      children: [
                        Icon(
                          Icons.business_outlined,
                          size: 18,
                          color: isSelected ? primaryColor : Colors.grey.shade600,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            company.company,
                            style: appTextStyle(
                              size: 13,
                              weight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              color: isSelected ? primaryColor : darkColor,
                            ),
                          ),
                        ),
                        if (isSelected)
                          const Icon(
                            Icons.check_rounded,
                            size: 18,
                            color: primaryColor,
                          ),
                      ],
                    ),
                  );
                }).toList();
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  selectedCompanyName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: appTextStyle(
                                    size: 16,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 2),
                              const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 22,
                                color: primaryColor,
                              ),
                            ],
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
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              IconButton(
                onPressed: _openSettings,
                tooltip: 'Settings',
                icon: const Icon(
                  Icons.settings_outlined,
                  color: primaryColor,
                  size: 23,
                ),
              ),
              IconButton(
                onPressed: _openProfile,
                tooltip: 'Profile',
                icon: const Icon(
                  Icons.account_circle_outlined,
                  color: primaryColor,
                  size: 25,
                ),
              ),
              const SizedBox(width: 6),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'add_company',
            onPressed: _addCompany,
            backgroundColor: darkColor,
            foregroundColor: Colors.white,
            elevation: 2,
            icon: const Icon(
              Icons.add_business,
              size: 19,
            ),
            label: Text(
              'Add Company',
              style: appTextStyle(
                size: 12,
                weight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
          body: isLoading
              ? const Center(
            child: CircularProgressIndicator(
              color: primaryColor,
            ),
          )
              : _buildDashboardBody(),
        );
      },
    );
  }

  // DASHBOARD BODY

  Widget _buildDashboardBody() {
    final employees = _companyEmployees;

    // Build attendance lookup once instead of searching repeatedly.
    final attendanceMap = <int, AttendanceModel>{
      for (final attendance in controller.attendanceList)
        ?attendance.employeeId: attendance,
    };

    AttendanceModel attendanceForEmployee(dynamic employee) {
      final employeeId = employee.id ?? 0;

      return attendanceMap[employeeId] ??
          AttendanceModel(
            employeeId: employeeId,
            employeeName: employee.name,
            date: '',
            status: 'Unmarked',
            checkInTime: '',
          );
    }

    final present = employees
        .where((employee) =>
    attendanceForEmployee(employee).status == 'Present')
        .length;

    final absent = employees
        .where((employee) =>
    attendanceForEmployee(employee).status == 'Absent')
        .length;

    final total = employees.length;
    final unmarked = total - present - absent;

    final filteredEmployees = employees.where((employee) {
      final matchesSearch = searchQuery.isEmpty ||
          employee.name.toString().toLowerCase().contains(searchQuery) ||
          employee.department.toString().toLowerCase().contains(searchQuery) ||
          employee.mobile.toString().toLowerCase().contains(searchQuery) ||
          employee.designation.toString().toLowerCase().contains(searchQuery);

      final status = attendanceForEmployee(employee).status;

      final matchesFilter = switch (selectedFilter) {
        'Present' => status == 'Present',
        'Absent' => status == 'Absent',
        'Unmarked' => status == 'Unmarked',
        _ => true,
      };

      return matchesSearch && matchesFilter;
    }).toList();

    return RefreshIndicator(
      color: primaryColor,
      onRefresh: _refreshDashboard,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 13, 14, 90),
        children: [
          // MERGED WELCOME & ATTENDANCE OVERVIEW CARD
          _buildWelcomeAndAttendanceCard(
            total: total,
            present: present,
            absent: absent,
            unmarked: unmarked,
          ),

          const SizedBox(height: 12),

          // SUMMARY CARDS

          Row(
            children: [
              Expanded(
                child: _SummaryCard(
                  title: 'Total Staff',
                  value: total,
                  icon: Icons.groups_outlined,
                  color: primaryColor,
                  cardColor: lightGreenColor,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _SummaryCard(
                  title: 'Present',
                  value: present,
                  icon: Icons.check_circle_outline_rounded,
                  color: presentColor,
                  cardColor: const Color(0xffE8F7EF),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _SummaryCard(
                  title: 'Absent',
                  value: absent,
                  icon: Icons.cancel_outlined,
                  color: absentColor,
                  cardColor: const Color(0xffFFF0F1),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // STAFF DIRECTORY

          Row(
            children: [
              Text(
                'Staff Directory',
                style: appTextStyle(
                  size: 16,
                  weight: FontWeight.w700,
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
            onChanged: _onSearchChanged,
            onClear: _clearSearch,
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
                  onTap: () => _selectFilter('All'),
                ),
                _FilterChip(
                  label: 'Present',
                  count: present,
                  color: presentColor,
                  selected: selectedFilter == 'Present',
                  onTap: () => _selectFilter('Present'),
                ),
                _FilterChip(
                  label: 'Absent',
                  count: absent,
                  color: absentColor,
                  selected: selectedFilter == 'Absent',
                  onTap: () => _selectFilter('Absent'),
                ),
                _FilterChip(
                  label: 'Unmarked',
                  count: unmarked,
                  color: Colors.orange,
                  selected: selectedFilter == 'Unmarked',
                  onTap: () => _selectFilter('Unmarked'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // EMPLOYEE LIST

          if (filteredEmployees.isEmpty)
            EmptyState(
              isSearching:
              searchQuery.isNotEmpty || selectedFilter != 'All',
            )
          else
            ...filteredEmployees.map((employee) {
              final attendance = attendanceForEmployee(employee);

              return EmployeeCard(
                name: employee.name,
                designation: employee.designation,
                department: employee.department,
                mobile: employee.mobile,
                status: attendance.status,
              );
            }),
        ],
      ),
    );
  }

  // WELCOME & ATTENDANCE OVERVIEW CARD

  Widget _buildWelcomeAndAttendanceCard({
    required int total,
    required int present,
    required int absent,
    required int unmarked,
  }) {
    final percentage = total == 0 ? 0.0 : present / total;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // WELCOME HEADER
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Image.asset(
                          AppImages.appLogo,
                          height: 40,
                          width: 40,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Good day! 👋',
                          style: appTextStyle(
                            size: 18,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 4),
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
              InkWell(
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LogsView(),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: primaryAppColor,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Text(
                      'Logs',
                      style: appTextStyle(
                        size: 13,
                        color: Colors.white,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),

            ],
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1, color: borderColor),
          ),

          // TODAY'S ATTENDANCE SECTION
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
                    const SizedBox(height: 4),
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
                height: 50,
                width: 50,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: percentage,
                        strokeWidth: 5,
                        strokeCap: StrokeCap.round,
                        backgroundColor: const Color(0xffE8EEEE),
                        valueColor: const AlwaysStoppedAnimation(presentColor),
                      ),
                    ),
                    Text(
                      '${(percentage * 100).round()}%',
                      style: appTextStyle(
                        size: 11,
                        weight: FontWeight.w700,
                        color: presentColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: percentage,
              minHeight: 7,
              backgroundColor: const Color(0xffFCE4E8),
              valueColor: const AlwaysStoppedAnimation(presentColor),
            ),
          ),
          const SizedBox(height: 12),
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

// SUMMARY CARD

class _SummaryCard extends StatelessWidget {
  final String title;
  final int value;
  final IconData icon;
  final Color color;
  final Color cardColor;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.cardColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                height: 32,
                width: 32,
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: color,
                ),
              ),
              Flexible(
                child: Text(
                  '$value',
                  style: appTextStyle(
                    size: 16,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: appTextStyle(
              size: 10,
              color: mutedColor,
            ),
          ),
        ],
      ),
    );
  }
}

// OVERVIEW LABEL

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
            color: Colors.grey,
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
