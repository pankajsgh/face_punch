import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:face_punch/core/theme/colors.dart';
import 'package:face_punch/core/ulitls/utility.dart';
import 'package:face_punch/ui/dashboard/presentaion/dashboard.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart';

class EmployeeCard extends StatelessWidget {
  final String name;
  final String designation;
  final String department;
  final String mobile;
  final String status;
  final String photo;

  const EmployeeCard({
    required this.name,
    required this.designation,
    required this.department,
    required this.mobile,
    required this.status,
    required this.photo,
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
                        primaryAppColor.withValues(alpha: 0.15),
                        primaryAppColor.withValues(alpha: 0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(13),
                  ),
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

Widget buildPhoto(String path, BuildContext context, {double size = 40}) {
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
    borderRadius: BorderRadiusGeometry.circular(8),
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

class EmptyState extends StatelessWidget {
  final bool isSearching;

  const EmptyState({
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
          Icon(
            Icons.people_outline_rounded,
            size: 36,
            color: primaryAppColor,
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
