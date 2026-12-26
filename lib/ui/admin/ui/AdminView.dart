import 'package:face_punch/core/ulitls/utility.dart';
import 'package:face_punch/core/vars/global_vars.dart';
import 'package:face_punch/core/widget/toast.dart';
import 'package:face_punch/ui/dashboard/presentaion/add_employee_dialog.dart';
import 'package:face_punch/ui/dashboard/presentaion/dashboard.dart';
import 'package:face_punch/ui/dashboard/presentaion/profile_page.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:face_punch/core/database/repositories/employee_repository.dart';
import 'package:face_punch/core/models/employee_model.dart';
import 'package:face_punch/core/routes/routes.dart';
import 'package:face_punch/core/session/session_manager.dart';
import 'package:face_punch/core/theme/colors.dart';
import 'package:face_punch/ui/admin/ui/update_staff_photo.dart';
import 'package:face_punch/ui/main/model/employee_photo_value_model.dart';
import 'package:google_fonts/google_fonts.dart';

class AdminView extends StatefulWidget {
  const AdminView({super.key});

  @override
  State<AdminView> createState() => _AdminViewState();
}


class _AdminViewState extends State<AdminView> with SingleTickerProviderStateMixin {

  late final TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  Timer? _searchTimer;

  List<EmployeeModel> _allEmployees = [];
  List<EmployeeModel> _notEnrolledEmployees = [];
  List<EmployeeModel> _enrolledEmployees = [];

  bool _isLoading = false;
  bool _isDeleting = false;

  String get _searchQuery => _searchController.text.trim().toLowerCase();

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 2, vsync: this);

    getEmployeeData();
  }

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
    if (mounted) {
      getEmployeeData();
    }
  }


  // --------------------------------------------------
  // EMPLOYEE DATA
  // --------------------------------------------------

  Future<void> getEmployeeData() async {
    if (_isLoading) {
      // A new search or refresh should be allowed to replace
      // the previous request.
    }

    setState(() => _isLoading = true);

    try {
      final employees = await EmployeeRepository.getAllEmployees(
        companyId: GlobalVars.company.cid,
      );

      if (!mounted) return;

      _allEmployees = employees;

      _filterEmployees();

    } catch (e) {
      if (!mounted) return;

      _showMessage('Unable to load employees: $e');

    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // --------------------------------------------------
  // FILTER EMPLOYEES
  // --------------------------------------------------

  void _filterEmployees() {
    final query = _searchQuery;

    final filtered = _allEmployees.where((employee) {
      if (query.isEmpty) return true;

      final name = employee.name.toLowerCase();
      final code = (employee.emplCode ?? '').toLowerCase();
      final designation = employee.designation.toLowerCase();

      return name.contains(query) ||
          code.contains(query) ||
          designation.contains(query);
    }).toList();

    _notEnrolledEmployees = filtered.where((employee) {
      return employee.photoValue == null ||
          employee.photoValue!.isEmpty;
    }).toList();

    _enrolledEmployees = filtered.where((employee) {
      return employee.photoValue != null &&
          employee.photoValue!.isNotEmpty;
    }).toList();
  }

  // --------------------------------------------------
  // SEARCH
  // --------------------------------------------------

  void _onSearchChanged(String value) {
    _searchTimer?.cancel();

    _searchTimer = Timer(
      const Duration(milliseconds: 400),
          () {
        if (!mounted) return;

        setState(_filterEmployees);
      },
    );
  }

  // --------------------------------------------------
  // COMPANY SELECTION
  // --------------------------------------------------

  Future<void> showCompanySelectDialog() async {
    final companyList = GlobalVars.companyList;

    CompanyItem? selectedCompany = GlobalVars.company;

    final result = await showDialog<CompanyItem>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, updateDialog) {
            return PopScope(
              canPop: false,
              child: AlertDialog(
                backgroundColor: Colors.white,
                insetPadding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 24,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                title: Text(
                  'Select Company',
                  style: GoogleFonts.roboto(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                content: SizedBox(
                  width: double.maxFinite,
                  height: 250,
                  child: ListView.separated(
                    itemCount: companyList.length,
                    separatorBuilder: (_, __) =>
                    const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final company = companyList[index];
                      final isSelected = selectedCompany == company;

                      return InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          selectedCompany = company;
                          updateDialog(() {});

                          Future.delayed(
                            const Duration(milliseconds: 150),
                                () {
                              if (dialogContext.mounted) {
                                Navigator.pop(dialogContext, company);
                              }
                            },
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? primaryAppColor
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? primaryAppColor
                                  : Colors.grey.shade200,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  company.company,
                                  style: GoogleFonts.roboto(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.black87,
                                  ),
                                ),
                              ),
                              if (isSelected)
                                const Icon(
                                  Icons.check_circle,
                                  color: Colors.white,
                                  size: 20,
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (result != null) {
      GlobalVars.company = result;

      _searchController.clear();

      await getEmployeeData();
    }
  }

  // --------------------------------------------------
  // SETTINGS BOTTOM SHEET
  // --------------------------------------------------

  void openSettingsSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          initialChildSize: 0.55,
          minChildSize: 0.35,
          maxChildSize: 0.85,
          expand: false,
          builder: (context, controller) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(25),
                ),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 12),

                  Container(
                    height: 5,
                    width: 45,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                    child: Row(
                      children: [
                        Text(
                          'Settings',
                          style: GoogleFonts.roboto(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: ListView(
                      controller: controller,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        _settingsTile(
                          icon: Icons.business_outlined,
                          title: 'Company',
                          value: GlobalVars.company.company,
                          onTap: () {
                            Navigator.pop(sheetContext);
                            showCompanySelectDialog();
                          },
                        ),

                        _settingsTile(
                          icon: Icons.face_retouching_natural,
                          title: 'Face Detection Check',
                          value: 'Normal',
                          onTap: () {},
                        ),

                        const SizedBox(height: 15),

                        InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () async {
                            await SessionManager.removeLogin();

                            if (!mounted) return;

                            Navigator.pop(sheetContext);

                            Navigator.pushNamedAndRemoveUntil(
                              this.context,
                              Routes.login,
                                  (route) => false,
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.logout_rounded,
                                  color: Colors.red,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Logout',
                                  style: GoogleFonts.roboto(
                                    color: Colors.red,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 25),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _settingsTile({
    required IconData icon,
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        child: ListTile(
          dense: true,
          onTap: onTap,
          leading: Icon(
            icon,
            color: primaryAppColor,
            size: 23,
          ),
          title: Text(
            title,
            style: GoogleFonts.roboto(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            value,
            style: GoogleFonts.roboto(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
          trailing: const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 14,
            color: Colors.grey,
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // EMPLOYEE IMAGE
  // --------------------------------------------------

  Widget _buildEmployeeImage(
      String? photo, {
        double size = 48,
      }) {
    Widget placeholder() {
      return Container(
        height: size,
        width: size,
        decoration: BoxDecoration(
          color: const Color(0xFFE0F2F1),
          borderRadius: BorderRadius.circular(size),
        ),
        alignment: Alignment.center,
        child: Icon(
          Icons.person,
          color: primaryAppColor,
          size: size * 0.55,
        ),
      );
    }

    if (photo == null || photo.trim().isEmpty) {
      return placeholder();
    }

    final isNetwork = photo.startsWith('http://') ||
        photo.startsWith('https://');

    if (isNetwork) {
      return ClipOval(
        child: CachedNetworkImage(
          imageUrl: photo,
          width: size,
          height: size,
          fit: BoxFit.cover,
          placeholder: (_, __) => placeholder(),
          errorWidget: (_, __, ___) => placeholder(),
        ),
      );
    }

    return ClipOval(
      child: Image.file(
        File(photo),
        height: size,
        width: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => placeholder(),
      ),
    );
  }

  // --------------------------------------------------
  // EMPLOYEE LIST
  // --------------------------------------------------

  Widget _employeeListView(
      List<EmployeeModel> employees, {
        required bool isEnrolled,
      }) {
    if (employees.isEmpty) {
      return _emptyState(isEnrolled);
    }

    return RefreshIndicator(
      onRefresh: getEmployeeData,
      color: primaryAppColor,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 15),
        itemCount: employees.length,
        separatorBuilder: (_, __) => const SizedBox(height: 7),
        itemBuilder: (context, index) {
          final employee = employees[index];

          return _employeeCard(
            employee,
            isEnrolled: isEnrolled,
          );
        },
      ),
    );
  }

  Widget _employeeCard(
      EmployeeModel employee, {
        required bool isEnrolled,
      }) {
    final photo = employee.photo;
    final employeeCode = employee.emplCode ?? '';
    final designation = employee.designation.isNotEmpty
        ? employee.designation
        : 'No designation';

    final statusColor = isEnrolled
        ? Colors.green.shade700
        : Colors.orange.shade800;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _onEmployeeTap(
            employee,
            isEnrolled: isEnrolled,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 11,
            ),
            child: Row(
              children: [
                // Employee Image
                GestureDetector(
                  onTap: photo != null && photo.isNotEmpty
                      ? () => showImageZoom(
                    context: context,
                    url: photo,
                  )
                      : null,
                  child: _buildEmployeeImage(
                    photo,
                    size: 52,
                  ),
                ),

                const SizedBox(width: 12),

                // Employee Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Name and Designation
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              employee.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.roboto(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF1E293B),
                              ),
                            ),
                          ),

                          const SizedBox(width: 6),


                        ],
                      ),

                      // Employee Code
                      if (employeeCode.isNotEmpty || designation.isNotEmpty) ...[
                        const SizedBox(height: 7),
                        Row(
                          children: [
                            // Employee Code
                            if (employeeCode.isNotEmpty) ...[
                              Icon(
                                Icons.badge_outlined,
                                size: 13,
                                color: Colors.grey.shade500,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                employeeCode,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.roboto(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                            ] else
                              const Spacer(),

                            const SizedBox(width: 8),

                            // Designation
                            if (designation.isNotEmpty)
                              Flexible(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF0F7F6),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    designation,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.end,
                                    style: GoogleFonts.roboto(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFF0F766E),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // Enrollment Status
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isEnrolled
                        ? const Color(0xFFE8F5E9)
                        : const Color(0xFFFFF3E0),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isEnrolled
                            ? Icons.check_circle
                            : Icons.pending_outlined,
                        size: 12,
                        color: statusColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isEnrolled ? 'Enrolled' : 'Pending',
                        style: GoogleFonts.roboto(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 5),

                // Arrow
                Icon(
                  Icons.chevron_right_rounded,
                  size: 21,
                  color: Colors.grey.shade400,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  Widget _emptyState(bool isEnrolled) {
    final title = isEnrolled
        ? 'No enrolled employees'
        : 'No employees to enroll';

    final subtitle = _searchQuery.isNotEmpty
        ? 'Try searching with another name or employee code.'
        : 'Employee records will appear here.';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isEnrolled
                  ? Icons.face_retouching_natural
                  : Icons.person_search_rounded,
              size: 45,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.roboto(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.roboto(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // EMPLOYEE NAVIGATION
  // --------------------------------------------------

  Future<void> _onEmployeeTap(
      EmployeeModel employee, {
        required bool isEnrolled,
      }) async {
    if (isEnrolled) {
      final shouldRetake = await _showProfileBottomSheet(employee);

      if (!mounted || !shouldRetake) return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ConfigureStaffScreen(
          staffName: employee.name,
          staffId: employee.id.toString(),
          staffType: employee.designation,
          staffCode: employee.emplCode ?? '',
        ),
      ),
    );

    if (!mounted) return;

    await getEmployeeData();
  }

  // --------------------------------------------------
  // EMPLOYEE PROFILE BOTTOM SHEET
  // --------------------------------------------------

  Future<bool> _showProfileBottomSheet(EmployeeModel employee) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(22),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(sheetContext, false),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),

                _buildEmployeeImage(
                  employee.photo,
                  size: 90,
                ),

                const SizedBox(height: 12),

                Text(
                  employee.name,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.roboto(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  employee.designation,
                  style: GoogleFonts.roboto(
                    fontSize: 12,
                    color: primaryAppColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                if (employee.emplCode != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    employee.emplCode!,
                    style: GoogleFonts.roboto(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],

                const SizedBox(height: 25),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _isDeleting
                            ? null
                            : () async {
                          // Connect your delete API/local DB operation here.
                          _showMessage(
                            'Delete photo operation is not configured yet.',
                          );
                        },
                        icon: const Icon(
                          Icons.delete_outline,
                          size: 18,
                        ),
                        label: const Text('Delete Photo'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          backgroundColor: Colors.red.shade50,
                          side: BorderSide.none,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(sheetContext, true);
                        },
                        icon: const Icon(
                          Icons.camera_alt_outlined,
                          size: 18,
                        ),
                        label: const Text('Retake Photo'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryAppColor,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );

    return result ?? false;
  }

  // --------------------------------------------------
  // COMMON
  // --------------------------------------------------

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  // --------------------------------------------------
  // DISPOSE
  // --------------------------------------------------

  @override
  void dispose() {
    _searchTimer?.cancel();
    _searchController.dispose();
    _tabController.dispose();

    super.dispose();
  }

  // --------------------------------------------------
  // UI
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        leadingWidth: 40,
        title: Text(
          GlobalVars.company.company,
          style: GoogleFonts.roboto(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _isLoading ? null : getEmployeeData,
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: openSettingsSheet,
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 5),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(53),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 5,
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: primaryAppColor,
                borderRadius: BorderRadius.circular(10),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              indicatorPadding: const EdgeInsets.all(3),
              dividerColor: Colors.transparent,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.black87,
              labelStyle: GoogleFonts.roboto(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
              unselectedLabelStyle: GoogleFonts.roboto(
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
              tabs: [
                Tab(
                  child: _buildTabLabel(
                    'Not Enrolled',
                    _notEnrolledEmployees.length,
                  ),
                ),
                Tab(
                  child: _buildTabLabel(
                    'Enrolled',
                    _enrolledEmployees.length,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      body: Column(
        children: [
          // SEARCH
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: SizedBox(
              height: 44,
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                style: GoogleFonts.roboto(fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Search staff by name, code...',
                  hintStyle: GoogleFonts.roboto(
                    fontSize: 13,
                    color: Colors.grey.shade500,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: primaryAppColor,
                    size: 21,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                    onPressed: () {
                      _searchController.clear();
                      _searchTimer?.cancel();
                      setState(_filterEmployees);
                    },
                    icon: const Icon(Icons.close, size: 18),
                  )
                      : null,
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(11),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(11),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(11),
                    borderSide: BorderSide(
                      color: primaryAppColor,
                      width: 1,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // CONTENT
          Expanded(
            child: _isLoading
                ? Center(
              child: CircularProgressIndicator(
                color: primaryAppColor,
              ),
            )
                : TabBarView(
              controller: _tabController,
              children: [
                _employeeListView(
                  _notEnrolledEmployees,
                  isEnrolled: false,
                ),
                _employeeListView(
                  _enrolledEmployees,
                  isEnrolled: true,
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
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

  Widget _buildTabLabel(String title, int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            title,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 7),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 7,
            vertical: 2,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            count.toString(),
            style: GoogleFonts.roboto(
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}


