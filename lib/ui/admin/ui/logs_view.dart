
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:face_punch/core/constants/app_constants.dart';
import 'package:face_punch/core/database/repositories/attendance_repository.dart';
import 'package:face_punch/core/database/repositories/employee_repository.dart';
import 'package:face_punch/core/models/attendance_model.dart';
import 'package:face_punch/core/ulitls/utility.dart';
import 'package:face_punch/core/vars/global_vars.dart';
import 'package:face_punch/core/widget/widget_updater.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../model/model_attendance_logs.dart';

class LogsView extends StatefulWidget {
  const LogsView({super.key});

  @override
  State<LogsView> createState() => _LogsViewState();
}

class _LogsViewState extends State<LogsView> {
  final DateTime _today = DateTime.now();
  DateTime currentDate = DateTime.now();

  final WidgetUpdater stateUpdateWidget = WidgetUpdater();
  final TextEditingController searchController = TextEditingController();

  ModelAttendanceLogs? modelAttendanceLogs;

  bool isLoading = true;
  String selectedFilter = 'All';

  static const Color primary = Color(0xFF0F766E);
  static const Color background = Color(0xFFF5F8F8);
  static const Color textDark = Color(0xFF1E293B);
  static const Color muted = Color(0xFF64748B);

  String get formattedDate =>
      '${currentDate.year}-'
          '${currentDate.month.toString().padLeft(2, '0')}-'
          '${currentDate.day.toString().padLeft(2, '0')}';

  List<AttendanceModel> get attendanceList =>
      modelAttendanceLogs?.employeeList ?? [];

  List<AttendanceModel> get filteredList {
    final query = searchController.text.trim().toLowerCase();

    return attendanceList.where((log) {
      final matchesSearch =
          log.name.toLowerCase().contains(query) ||
              (log.emplCode).toLowerCase().contains(query);

      final matchesFilter = selectedFilter == 'All' ||
          log.status.toLowerCase() == selectedFilter.toLowerCase();

      return matchesSearch && matchesFilter;
    }).toList();
  }

  int get presentCount => attendanceList
      .where((e) => e.status.toLowerCase() == 'present')
      .length;

  int get lateCount => attendanceList
      .where((e) => e.status.toLowerCase() == 'late')
      .length;

  int get absentCount => attendanceList
      .where((e) => e.status.toLowerCase() == 'absent')
      .length;

  @override
  void initState() {
    super.initState();
    getlogsData();
  }

  Future<void> getlogsData() async {
    if (mounted) {
      setState(() => isLoading = true);
    }

    final companyId = GlobalVars.company.cid;
    final companyEmployees = companyId.isNotEmpty
        ? await EmployeeRepository.getAllEmployees(companyId: companyId)
        : [];
    final companyEmpIds = companyEmployees.map((e) => e.id).whereType<int>().toSet();

    final allLogs = await AttendanceRepository.getAllAttendance();

    if (!mounted) return;

    final filteredLogs = allLogs.where((log) {
      final matchesDate = log.date == formattedDate;
      final matchesCompany = companyId.isEmpty ||
          (log.employeeId != null && companyEmpIds.contains(log.employeeId));

      return matchesDate && matchesCompany;
    }).toList();

    modelAttendanceLogs = ModelAttendanceLogs(
      code: 200,
      error: false,
      nums: filteredLogs.length.toString(),
      totalData: filteredLogs.length.toString(),
      msg: 'Success',
      employeeList: filteredLogs,
    );

    setState(() => isLoading = false);
  }

  void changeDate(int days) {
    final newDate = currentDate.add(Duration(days: days));

    if (newDate.isAfter(_today)) return;

    setState(() {
      currentDate = newDate;
      selectedFilter = 'All';
    });

    getlogsData();
  }

  String get dateLabel {
    if (formattedDate ==
        '${_today.year}-${_today.month.toString().padLeft(2, '0')}-${_today.day.toString().padLeft(2, '0')}') {
      return 'Today';
    }

    return '${currentDate.day} ${monthName[currentDate.month]}, ${currentDate.year}';
  }

  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'present':
        return const Color(0xFF059669);
      case 'late':
        return const Color(0xFFD97706);
      case 'absent':
        return const Color(0xFFE11D48);
      default:
        return muted;
    }
  }

  Widget buildPhoto(String path, {double size = 36}) {
    if (path.isEmpty) {
      return CircleAvatar(
        radius: size / 2,
        backgroundColor: const Color(0xFFE0F2F1),
        child: Icon(Icons.person, color: primary, size: size * .55),
      );
    }

    final isNetwork =
        path.startsWith('http://') || path.startsWith('https://');

    return ClipOval(
      child: InkWell(
        onTap: () => showImageZoomQtr(context: context, url: path),
        child: isNetwork
            ? CachedNetworkImage(
          imageUrl: path,
          height: size,
          width: size,
          fit: BoxFit.cover,
          errorWidget: (_, __, ___) => Icon(
            Icons.person,
            color: primary,
            size: size * .4,
          ),
        )
            : Image.file(
          File(path),
          height: size,
          width: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Icon(
            Icons.person,
            color: primary,
            size: size * .4,
          ),
        ),
      ),
    );
  }

  Widget buildSummaryCard(
      String title,
      int count,
      IconData icon,
      Color color,
      String filter,
      ) {
    final selected = selectedFilter == filter;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            selectedFilter = selected ? 'All' : filter;
          });
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 9,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? color : const Color(0xFFE8EEEE),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 17, color: color),
                  const Spacer(),
                  Text(
                    count.toString(),
                    style: GoogleFonts.roboto(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: textDark,
                    ),
                  ),
                ],
              ),
              Text(
                title,
                style: GoogleFonts.roboto(
                  fontSize: 11,
                  color: muted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildDateSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8EEEE)),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => changeDate(-1),
            child: const Icon(
              Icons.chevron_left,
              color: primary,
              size: 26,
            ),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  dateLabel,
                  style: GoogleFonts.roboto(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: textDark,
                  ),
                ),
                const SizedBox(width: 20),
                Text(
                  '${daysName[currentDate.weekday] ?? ''}',
                  style: const TextStyle(
                    color: muted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: () => changeDate(1),
            child: Icon(
              Icons.chevron_right,
              color: formattedDate ==
                  '${_today.year}-${_today.month.toString().padLeft(2, '0')}-${_today.day.toString().padLeft(2, '0')}'
                  ? Colors.grey.shade300
                  : primary,
              size: 26,
            ),
          ),
          const SizedBox(width: 5),
          InkWell(
            onTap: () {
              setState(() {
                currentDate = _today;
                selectedFilter = 'All';
              });
              getlogsData();
            },
            child: const Text(
              'Today',
              style: TextStyle(
                color: primary,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSearch() {
    return TextField(
      controller: searchController,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: 'Search employee or ID...',
        hintStyle: const TextStyle(fontSize: 13, color: muted),
        prefixIcon: const Icon(Icons.search, color: primary, size: 21),
        suffixIcon: searchController.text.isNotEmpty
            ? IconButton(
          onPressed: () {
            searchController.clear();
            setState(() {});
          },
          icon: const Icon(Icons.close, size: 18),
        )
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE8EEEE)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE8EEEE)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primary),
        ),
      ),
    );
  }

  Widget buildTimeRow({
    required IconData icon,
    required String title,
    required String time,
    required Color color,
    required String user,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: .10),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 11,
                  color: muted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                time.isEmpty ? '--:--' : time,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: textDark,
                ),
              ),
            ],
          ),
        ),

      ],
    );
  }

  Widget buildAttendanceCard(AttendanceModel log) {
    final color = statusColor(log.status);

    return InkWell(
      onTap: () => showAttendanceDetails(log),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE8EEEE)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                buildPhoto(log.checkinPhoto),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        log.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: textDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        log.emplCode,
                        style: const TextStyle(
                          fontSize: 11,
                          color: muted,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    log.status,
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                const Icon(
                  Icons.chevron_right,
                  color: muted,
                  size: 19,
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 11),
              child: Divider(height: 1, color: Color(0xFFEDF1F1)),
            ),
            Row(
              children: [
                Expanded(
                  child: buildTimeRow(
                    icon: Icons.login,
                    title: 'Check In',
                    time: log.checkin,
                    color: const Color(0xFF059669),
                    user: log.checkInBy,
                  ),
                ),
                Container(
                  height: 32,
                  width: 1,
                  color: const Color(0xFFE8EEEE),
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                ),
                Expanded(
                  child: buildTimeRow(
                    icon: Icons.logout,
                    title: 'Check Out',
                    time: log.checkout,
                    color: const Color(0xFFE11D48),
                    user: log.checkOutBy,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void showAttendanceDetails(AttendanceModel log) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 25),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(22),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  height: 4,
                  width: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  buildPhoto(log.checkinPhoto, size: 56),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          log.name,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          log.emplCode,
                          style: const TextStyle(
                            color: muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    log.status,
                    style: TextStyle(
                      color: statusColor(log.status),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 10),
              const Text(
                'Attendance Details',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 15),
              buildDetailRow(
                'Date',
                formattedDate,
                Icons.calendar_today,
              ),
              buildDetailRow(
                'Check In',
                log.checkin.isEmpty ? 'Not recorded' : log.checkin,
                Icons.login,
                  photo: log.checkinPhoto
              ),
              buildDetailRow(
                'Check In By',
                log.checkInBy.isEmpty ? '-' : log.checkInBy,
                Icons.person_outline,
              ),
              buildDetailRow(
                'Check Out',
                log.checkout.isEmpty ? '-' : log.checkout,
                Icons.logout,
                  photo: log.checkOutPhoto
              ),
              buildDetailRow(
                'Check Out By',
                log.checkOutBy.isEmpty ? '-' : log.checkOutBy,
                Icons.person_outline,
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  Widget buildDetailRow(String title, String value, IconData icon, {String? photo}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 17, color: primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(color: muted, fontSize: 12),
            ),
          ),
          if(value.isNotEmpty && value!='-')
          if(photo!=null)
            buildPhoto(photo!),
          SizedBox(width: 10,),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
              color: textDark,
            ),
          ),

        ],
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    stateUpdateWidget.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: textDark,
        elevation: 0,
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Attendance Logs',
              style: GoogleFonts.roboto(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: textDark,
              ),
            ),
            Text(
              GlobalVars.company.company,
              style: const TextStyle(
                fontSize: 11,
                color: muted,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: getlogsData,
            icon: const Icon(Icons.refresh, color: primary),
            tooltip: 'Refresh',
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
            child: Column(
              children: [
                buildSearch(),
                const SizedBox(height: 12),
                buildDateSelector(),
                const SizedBox(height: 12),
                Row(
                  children: [
                    buildSummaryCard(
                      'Present',
                      presentCount,
                      Icons.check_circle_outline,
                      const Color(0xFF059669),
                      'Present',
                    ),
                    const SizedBox(width: 8),
                    buildSummaryCard(
                      'Late',
                      lateCount,
                      Icons.schedule,
                      const Color(0xFFD97706),
                      'Late',
                    ),
                    const SizedBox(width: 8),
                    buildSummaryCard(
                      'Absent',
                      absentCount,
                      Icons.cancel_outlined,
                      const Color(0xFFE11D48),
                      'Absent',
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(
              child: CircularProgressIndicator(color: primary),
            )
                : filteredList.isEmpty
                ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.event_busy_outlined,
                    size: 48,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'No attendance records found',
                    style: TextStyle(
                      color: muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 14, 12, 20),
              itemCount: filteredList.length,
              itemBuilder: (context, index) =>
                  buildAttendanceCard(filteredList[index]),
            ),
          ),
        ],
      ),
    );
  }
}
