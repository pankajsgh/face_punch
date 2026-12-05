
import 'package:face_punch/core/routes/routes.dart';
import 'package:face_punch/core/session/session_manager.dart';
import 'package:face_punch/core/vars/global_vars.dart';
import 'package:face_punch/ui/dashboard/data/controller/dashboard_controller.dart';
import 'package:face_punch/ui/dashboard/presentaion/edit_profile_page.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const Color primaryColor = Color(0xff0F766E);
const Color darkColor = Color(0xff134E4A);
const Color mutedColor = Color(0xff64748B);
const Color backgroundColor = Color(0xffF5F8F8);
const Color borderColor = Color(0xffE8EEEE);

TextStyle profileTextStyle({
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

class ProfilePage extends StatelessWidget {
  final DashboardController controller;

  const ProfilePage({
    super.key,
    required this.controller,
  });

  Future<void> _editProfile(BuildContext context) async {
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const EditProfilePage(),
      ),
    );

    if (updated == true) {
      await controller.loadDashboardData();
    }
  }

  void _showLogoutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          'Log Out',
          style: profileTextStyle(
            size: 16,
            weight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Are you sure you want to log out of your account?',
          style: profileTextStyle(
            size: 12,
            color: mutedColor,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Cancel',
              style: profileTextStyle(
                size: 12,
                weight: FontWeight.w600,
                color: mutedColor,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);

              await SessionManager.logout();

              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  Routes.intro,
                      (route) => false,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xffEF4444),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
            child: Text(
              'Log Out',
              style: profileTextStyle(
                size: 12,
                weight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = controller.userModel;

    final name = user?.name.isNotEmpty == true
        ? user!.name
        : 'Welcome User';

    final email = user?.email.isNotEmpty == true
        ? user!.email
        : 'No Email Provided';

    final initial = name.trim().isNotEmpty
        ? name.trim()[0].toUpperCase()
        : 'U';

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        title: Text(
          'My Profile',
          style: profileTextStyle(
            size: 17,
            weight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => _editProfile(context),
            tooltip: 'Edit Profile',
            icon: const Icon(
              Icons.edit_outlined,
              color: primaryColor,
              size: 21,
            ),
          ),
          const SizedBox(width: 5),
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.fromLTRB(15, 14, 15, 25),
        children: [
          // PROFILE HEADER
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: primaryColor.withValues(alpha: 0.25),
                      width: 1.5,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 29,
                    backgroundColor: const Color(0xffE8F5F3),
                    child: Text(
                      initial,
                      style: profileTextStyle(
                        size: 23,
                        weight: FontWeight.w700,
                        color: primaryColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: profileTextStyle(
                          size: 15,
                          weight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: profileTextStyle(
                          size: 11,
                          color: mutedColor,
                        ),
                      ),
                      const SizedBox(height: 9),
                      Wrap(
                        spacing: 7,
                        runSpacing: 5,
                        children: [
                          _InfoChip(
                            icon: Icons.badge_outlined,
                            label: GlobalVars.roleId.isNotEmpty
                                ? GlobalVars.roleId
                                : 'Standard',
                          ),
                          _InfoChip(
                            icon: Icons.fingerprint_rounded,
                            label: 'ID: ${user?.id ?? 'N/A'}',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // PERSONAL INFORMATION
          const _SectionTitle(
            title: 'Personal Information',
            icon: Icons.person_outline_rounded,
          ),
          const SizedBox(height: 9),

          _ProfileSection(
            children: [
              _ProfileTile(
                icon: Icons.phone_android_rounded,
                label: 'Mobile Number',
                value: user?.mobile.isNotEmpty == true
                    ? user!.mobile
                    : 'N/A',
              ),
              _ProfileTile(
                icon: Icons.email_outlined,
                label: 'Email Address',
                value: user?.email.isNotEmpty == true
                    ? user!.email
                    : 'N/A',
              ),
              _ProfileTile(
                icon: Icons.location_on_outlined,
                label: 'Address',
                value: user?.address.isNotEmpty == true
                    ? user!.address
                    : 'N/A',
              ),
              _ProfileTile(
                icon: Icons.location_city_rounded,
                label: 'City & Pincode',
                value:
                '${user?.city.isNotEmpty == true ? user!.city : 'N/A'} • ${user?.pincode.isNotEmpty == true ? user!.pincode : 'N/A'}',
                showDivider: false,
              ),
            ],
          ),

          const SizedBox(height: 19),

          // COMPANY INFORMATION
          const _SectionTitle(
            title: 'Company Information',
            icon: Icons.business_outlined,
          ),
          const SizedBox(height: 9),

          _ProfileSection(
            children: [
              _ProfileTile(
                icon: Icons.apartment_rounded,
                label: 'Company / Organization',
                value: user?.orgName.isNotEmpty == true
                    ? user!.orgName
                    : 'N/A',
                showDivider: false,
              ),
            ],
          ),

          const SizedBox(height: 19),

          // APP SETTINGS
          const _SectionTitle(
            title: 'App Settings',
            icon: Icons.settings_outlined,
          ),
          const SizedBox(height: 9),

          _ProfileSection(
            children: [
              _ProfileTile(
                icon: Icons.smartphone_rounded,
                label: 'App Version',
                value: GlobalVars.appVersion,
              ),
              _ProfileTile(
                icon: Icons.storage_rounded,
                label: 'Storage Mode',
                value: GlobalVars.isOffline
                    ? 'SQLite Offline'
                    : 'Live Server',
                showDivider: false,
              ),
            ],
          ),

          const SizedBox(height: 25),

          // LOGOUT
          OutlinedButton.icon(
            onPressed: () => _showLogoutConfirmation(context),
            icon: const Icon(
              Icons.logout_rounded,
              size: 17,
              color: Color(0xffEF4444),
            ),
            label: Text(
              'Log Out',
              style: profileTextStyle(
                size: 13,
                weight: FontWeight.w600,
                color: const Color(0xffEF4444),
              ),
            ),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 46),
              backgroundColor: Colors.white,
              side: const BorderSide(
                color: Color(0xffFECACA),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          const SizedBox(height: 15),

          Center(
            child: Text(
              'Face Punch • ${GlobalVars.appVersion}',
              style: profileTextStyle(
                size: 10,
                color: mutedColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// SECTION TITLE

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionTitle({
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: primaryColor),
        const SizedBox(width: 7),
        Text(
          title,
          style: profileTextStyle(
            size: 13,
            weight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

// PROFILE SECTION

class _ProfileSection extends StatelessWidget {
  final List<Widget> children;

  const _ProfileSection({
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: children,
      ),
    );
  }
}

// PROFILE TILE

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool showDivider;

  const _ProfileTile({
    required this.icon,
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Container(
                height: 35,
                width: 35,
                decoration: BoxDecoration(
                  color: const Color(0xffE8F5F3),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  size: 17,
                  color: primaryColor,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: profileTextStyle(
                        size: 10,
                        color: mutedColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      value,
                      style: profileTextStyle(
                        size: 12,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          const Divider(
            height: 1,
            thickness: 0.7,
            color: Color(0xffF0F3F3),
          ),
      ],
    );
  }
}

// PROFILE INFO CHIP

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: const Color(0xffE8F5F3),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 11,
            color: primaryColor,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: profileTextStyle(
              size: 9,
              weight: FontWeight.w600,
              color: primaryColor,
            ),
          ),
        ],
      ),
    );
  }
}
