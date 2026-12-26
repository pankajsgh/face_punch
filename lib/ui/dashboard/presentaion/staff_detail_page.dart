import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:face_punch/core/ulitls/utility.dart';
import 'package:face_punch/ui/dashboard/presentaion/dashboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:face_punch/core/constants/app_constants.dart';
import 'package:face_punch/core/database/repositories/attendance_repository.dart';
import 'package:face_punch/core/models/attendance_model.dart';
import 'package:face_punch/core/models/employee_model.dart';
import 'package:face_punch/core/theme/colors.dart';
import 'package:face_punch/core/widget/toast.dart';

class StaffDetailPage extends StatefulWidget {
  final EmployeeModel employee;

  const StaffDetailPage({super.key, required this.employee});

  @override
  State<StaffDetailPage> createState() => _StaffDetailPageState();
}

class _StaffDetailPageState extends State<StaffDetailPage> {
  DateTime selectedMonth = DateTime.now();
  DateTime selectedDate = DateTime.now();
  List<AttendanceModel> monthAttendanceList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMonthAttendance();
  }

  Future<void> _loadMonthAttendance() async {
    setState(() => isLoading = true);
    if (widget.employee.id != null) {
      final list = await AttendanceRepository.getEmployeeAttendance(
        employeeId: widget.employee.id!,
        year: selectedMonth.year,
        month: selectedMonth.month,
      );
      if (mounted) {
        setState(() {
          monthAttendanceList = list;
          isLoading = false;
        });
      }
    } else {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _changeMonth(int increment) {
    setState(() {
      selectedMonth = DateTime(selectedMonth.year, selectedMonth.month + increment, 1);
      selectedDate = selectedMonth;
    });
    _loadMonthAttendance();
  }

  String _formatDateStr(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  AttendanceModel? _getAttendanceForDate(DateTime date) {
    final dateStr = _formatDateStr(date);
    final matches = monthAttendanceList.where((a) => a.date == dateStr);
    return matches.isNotEmpty ? matches.first : null;
  }

  String _calculateTotalHours(String checkIn, String checkOut) {
    if (checkIn.isEmpty || checkOut.isEmpty || checkOut == '-') return '';

    try {
      final inParts = checkIn.split(':').map(int.parse).toList();
      final outParts = checkOut.split(':').map(int.parse).toList();

      if (inParts.length >= 2 && outParts.length >= 2) {
        final inMinutes = inParts[0] * 60 + inParts[1];
        final outMinutes = outParts[0] * 60 + outParts[1];

        int diffMinutes = outMinutes - inMinutes;
        if (diffMinutes < 0) diffMinutes += 24 * 60;

        final hours = diffMinutes ~/ 60;
        final minutes = diffMinutes % 60;

        if (hours == 0) return '${minutes}m';
        if (minutes == 0) return '${hours}h';
        return '${hours}h ${minutes}m';
      }
    } catch (_) {}

    return '';
  }

  Widget buildPhoto(String path, BuildContext context, {double size = 46}) {
    if (path.isEmpty) {
      return CircleAvatar(
        radius: size / 2,
        backgroundColor: const Color(0xFFE0F2F1),
        child: Icon(Icons.person, color: Color(0xFF0F766E), size: size * .55),
      );
    }

    final isNetwork =
        path.startsWith('http://') || path.startsWith('https://');

    return ClipRRect(
      borderRadius: BorderRadiusGeometry.circular(40),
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
            color: Color(0xFF0F766E),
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
            color: Color(0xFF0F766E),
            size: size * .4,
          ),
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final emp = widget.employee;
    final initial = emp.name.trim().isNotEmpty ? emp.name.trim()[0].toUpperCase() : 'E';

    final presentDays = monthAttendanceList.where((a) => a.status == 'Present').length;
    final lateDays = monthAttendanceList.where((a) => a.status == 'Late').length;
    final absentDays = monthAttendanceList.where((a) => a.status == 'Absent').length;
    final photo = widget.employee.photo?? '';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F8),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 70,
        titleSpacing: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                primaryAppColor,
                const Color(0xFF134E4A),
              ],
            ),
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(22)),

          ),
        ),
        title: Row(
          children: [
            Container(
              height: 46,
              width: 46,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: Center(
                  child: photo.isEmpty? Text(
                    initial,
                    style: appTextStyle(
                      size: 20,
                      weight: FontWeight.w700,
                      color: primaryAppColor,
                    ),
                  ):buildPhoto(photo, context),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    emp.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.montserrat(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          emp.designation,
                          style: GoogleFonts.montserrat(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          emp.department,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.montserrat(
                            fontSize: 11,
                            color: Colors.white.withValues(alpha: 0.85),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      if (emp.mobile.isNotEmpty) {
                        Clipboard.setData(ClipboardData(text: emp.mobile));
                        Toast.show(
                          message: 'Mobile number copied: ${emp.mobile}',
                          type: ToastType.success,
                        );
                      }
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.phone_outlined, size: 14, color: Colors.white),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              emp.mobile,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.montserrat(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.badge_outlined, size: 14, color: Colors.white),
                      const SizedBox(width: 4),
                      Text(
                        emp.emplCode ?? 'EMP0${emp.id ?? ''}',
                        style: GoogleFonts.montserrat(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // MONTHLY STATS SUMMARY
            Row(
              children: [
                Expanded(child: _StatCard(title: 'Present', value: '$presentDays', color: presentColor, bg: const Color(0xffE8F7EF))),
                const SizedBox(width: 8),
                Expanded(child: _StatCard(title: 'Late', value: '$lateDays', color: lateColor, bg: const Color(0xffFFF7ED))),
                const SizedBox(width: 8),
                Expanded(child: _StatCard(title: 'Absent', value: '$absentDays', color: absentColor, bg: const Color(0xffFFF0F1))),
              ],
            ),
            const SizedBox(height: 12),

            // CALENDAR HEADER WITH MONTH SELECTOR
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(Icons.chevron_left, color: primaryAppColor),
                    onPressed: () => _changeMonth(-1),
                  ),
                  Text(
                    '${monthName[selectedMonth.month]} ${selectedMonth.year}',
                    style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.bold, color: primaryAppColor),
                  ),
                  IconButton(
                    icon: Icon(Icons.chevron_right, color: primaryAppColor),
                    onPressed: () => _changeMonth(1),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // MONTH CALENDAR GRID
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor),
              ),
              child: isLoading
                  ? SizedBox(
                      height: 250,
                      child: Center(child: CircularProgressIndicator(color: primaryAppColor)),
                    )
                  : _buildCalendarGrid(),
            ),
            const SizedBox(height: 16),

            // SELECTED DAY ATTENDANCE DETAIL CARD
            _buildDayDetailCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendarGrid() {
    final daysInMonth = DateUtils.getDaysInMonth(selectedMonth.year, selectedMonth.month);
    final firstWeekday = DateTime(selectedMonth.year, selectedMonth.month, 1).weekday; // 1 = Mon, 7 = Sun
    final offset = firstWeekday - 1;

    final totalGridCells = daysInMonth + offset;

    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Column(
      children: [
        // Weekday Headers
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: weekdays
              .map((day) => Expanded(
                    child: Center(
                      child: Text(
                        day,
                        style: GoogleFonts.montserrat(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: day == 'Sun' ? absentColor : mutedColor,
                        ),
                      ),
                    ),
                  ))
              .toList(),
        ),
        const SizedBox(height: 8),
        const Divider(height: 1, color: borderColor),
        const SizedBox(height: 8),

        // Month Grid
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: totalGridCells,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            childAspectRatio: 0.9,
          ),
          itemBuilder: (context, index) {
            if (index < offset) {
              return const SizedBox.shrink();
            }

            final day = index - offset + 1;
            final date = DateTime(selectedMonth.year, selectedMonth.month, day);
            final attendance = _getAttendanceForDate(date);
            final isSunday = date.weekday == DateTime.sunday;
            final isSelected = DateUtils.isSameDay(selectedDate, date);

            Color bgColor = Colors.grey.shade100;
            Color textColor = Colors.black87;
            String badgeText = '';

            if (attendance != null) {
              if (attendance.status == 'Present') {
                bgColor = const Color(0xffE8F7EF);
                textColor = presentColor;
                badgeText = 'P';
              } else if (attendance.status == 'Late') {
                bgColor = const Color(0xffFFF7ED);
                textColor = lateColor;
                badgeText = 'L';
              } else if (attendance.status == 'Absent') {
                bgColor = const Color(0xffFFF0F1);
                textColor = absentColor;
                badgeText = 'A';
              }
            } else if (isSunday) {
              bgColor = Colors.grey.shade200;
              textColor = Colors.grey.shade600;
              badgeText = 'OFF';
            }

            return InkWell(
              onTap: () {
                setState(() => selectedDate = date);
              },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                decoration: BoxDecoration(
                  color: isSelected ? primaryAppColor.withValues(alpha: 0.15) : bgColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected ? primaryAppColor : (attendance != null ? textColor.withValues(alpha: 0.3) : Colors.transparent),
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$day',
                      style: GoogleFonts.montserrat(
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                        color: isSelected ? primaryAppColor : (isSunday ? Colors.grey.shade600 : Colors.black87),
                      ),
                    ),
                    if (badgeText.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                        decoration: BoxDecoration(
                          color: textColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          badgeText,
                          style: const TextStyle(fontSize: 8, color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildDayDetailCard() {
    final attendance = _getAttendanceForDate(selectedDate);
    final dateFormatted = '${selectedDate.day} ${monthName[selectedDate.month]}, ${selectedDate.year}';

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
          Row(
            children: [
              Icon(Icons.calendar_today_outlined, size: 18, color: primaryAppColor),
              const SizedBox(width: 8),
              Text(dateFormatted, style: GoogleFonts.montserrat(fontSize: 14, fontWeight: FontWeight.bold)),
              const Spacer(),
              if (attendance != null) ...[
                if (_calculateTotalHours(attendance.checkin, attendance.checkout).isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: primaryAppColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.timer_outlined, size: 14, color: primaryAppColor),
                        const SizedBox(width: 4),
                        Text(
                          _calculateTotalHours(attendance.checkin, attendance.checkout),
                          style: GoogleFonts.montserrat(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: primaryAppColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: (attendance.status == 'Present' ? presentColor : (attendance.status == 'Late' ? lateColor : absentColor)).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    attendance.status,
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: attendance.status == 'Present' ? presentColor : (attendance.status == 'Late' ? lateColor : absentColor),
                    ),
                  ),
                ),
              ]
              else
                Text(
                  selectedDate.weekday == DateTime.sunday ? 'Weekly Off' : 'No Record',
                  style: GoogleFonts.montserrat(fontSize: 12, color: mutedColor),
                ),
            ],
          ),
          if (attendance != null) ...[
            const Divider(height: 20, color: borderColor),
            Row(
              children: [
                Expanded(
                  child: _TimeBox(
                    label: 'Check In',
                    time: attendance.checkin.isEmpty ? 'Not recorded' : attendance.checkin,
                    icon: Icons.login,
                    color: presentColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TimeBox(
                    label: 'Check Out',
                    time: attendance.checkout.isEmpty ? '-' : attendance.checkout,
                    icon: Icons.logout,
                    color: absentColor,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final Color bg;

  const _StatCard({required this.title, required this.value, required this.color, required this.bg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Text(value, style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 2),
          Text(title, style: GoogleFonts.montserrat(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _TimeBox extends StatelessWidget {
  final String label;
  final String time;
  final IconData icon;
  final Color color;

  const _TimeBox({required this.label, required this.time, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: GoogleFonts.montserrat(fontSize: 10, color: mutedColor)),
              Text(time, style: GoogleFonts.montserrat(fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}
