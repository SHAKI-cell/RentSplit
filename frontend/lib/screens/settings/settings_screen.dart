// screens/settings/settings_screen.dart
// App settings & profile screen with account info, preferences, and about.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../../controllers/auth_controller.dart';
import '../../widgets/custom_app_bar.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _auth = Get.find<AuthController>();

  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;

  // ── Section header ──────────────────────────────────────────────────────

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 1,
          color: AppColors.textMedium,
        ),
      ),
    );
  }

  // ── Reusable card wrapper ───────────────────────────────────────────────

  Widget _card({required Widget child}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  // ── Account section ─────────────────────────────────────────────────────

  Widget _buildAccountCard() {
    return _card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Obx(() {
          final user = _auth.currentUser.value;
          final name = user?.name ?? 'User';
          final email = user?.email ?? '';
          final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';

          return Column(
            children: [
              CircleAvatar(
                key: const Key('settings_avatar'),
                radius: 36,
                child: Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.primaryGradient,
                  ),
                  child: Center(
                    child: Text(
                      initial,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                email,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textLight,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  key: const Key('edit_profile_btn'),
                  onPressed: () {
                    Get.snackbar(
                      'Coming soon',
                      'Profile editing will be available in a future update.',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: AppColors.surfaceVariant,
                      colorText: AppColors.textDark,
                    );
                  },
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit Profile'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  // ── Preferences section ─────────────────────────────────────────────────

  Widget _buildPreferencesCard() {
    return _card(
      child: Column(
        children: [
          _switchTile(
            key: 'notifications_toggle',
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            value: _notificationsEnabled,
            onChanged: (v) => setState(() => _notificationsEnabled = v),
          ),
          const Divider(height: 1, indent: 56, color: AppColors.divider),
          Tooltip(
            message: 'Coming soon',
            child: _switchTile(
              key: 'dark_mode_toggle',
              icon: Icons.dark_mode_outlined,
              title: 'Dark Mode',
              value: _darkModeEnabled,
              onChanged: null,
            ),
          ),
          const Divider(height: 1, indent: 56, color: AppColors.divider),
          _infoTile(
            key: 'language_tile',
            icon: Icons.language_outlined,
            title: 'Language',
            trailing: 'English',
          ),
        ],
      ),
    );
  }

  Widget _switchTile({
    required String key,
    required IconData icon,
    required String title,
    required bool value,
    required ValueChanged<bool>? onChanged,
  }) {
    return Padding(
      key: Key(key),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textDark,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _infoTile({
    required String key,
    required IconData icon,
    required String title,
    required String trailing,
  }) {
    return Padding(
      key: Key(key),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textDark,
              ),
            ),
          ),
          Text(
            trailing,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textLight,
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right, size: 20, color: AppColors.textHint),
        ],
      ),
    );
  }

  // ── About section ───────────────────────────────────────────────────────

  Widget _buildAboutCard() {
    return _card(
      child: Column(
        children: [
          _aboutRow(
            key: 'app_version_tile',
            icon: Icons.info_outline,
            title: 'App Version',
            value: '1.0.0',
          ),
          const Divider(height: 1, indent: 56, color: AppColors.divider),
          _aboutRow(
            key: 'build_tile',
            icon: Icons.build_outlined,
            title: 'Build',
            value: '1',
          ),
          const Divider(height: 1, indent: 56, color: AppColors.divider),
          _tappableRow(
            key: 'privacy_policy_tile',
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy Policy',
            onTap: () {
              Get.snackbar(
                'Coming soon',
                'Privacy policy will be available shortly.',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: AppColors.surfaceVariant,
                colorText: AppColors.textDark,
              );
            },
          ),
          const Divider(height: 1, indent: 56, color: AppColors.divider),
          _tappableRow(
            key: 'terms_tile',
            icon: Icons.description_outlined,
            title: 'Terms of Service',
            onTap: () {
              Get.snackbar(
                'Coming soon',
                'Terms of service will be available shortly.',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: AppColors.surfaceVariant,
                colorText: AppColors.textDark,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _aboutRow({
    required String key,
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Padding(
      key: Key(key),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textDark,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tappableRow({
    required String key,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      key: Key(key),
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textDark,
                ),
              ),
            ),
            const Icon(Icons.chevron_right,
                size: 20, color: AppColors.textHint),
          ],
        ),
      ),
    );
  }

  // ── Danger zone ─────────────────────────────────────────────────────────

  Widget _buildDangerZone() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('logout_settings_btn'),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    title: const Text('Log Out?'),
                    content: const Text(
                        'You will need to sign in again to continue.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel',
                            style: TextStyle(color: AppColors.textLight)),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Log Out',
                            style: TextStyle(color: AppColors.error)),
                      ),
                    ],
                  ),
                );
                if (confirm == true) _auth.logout();
              },
              icon: const Icon(Icons.logout, size: 18),
              label: const Text('Log Out'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error.withValues(alpha: 0.85),
                side: BorderSide(
                    color: AppColors.error.withValues(alpha: 0.4)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('delete_account_btn'),
              onPressed: () {
                Get.snackbar(
                  'Delete Account',
                  'Contact support to delete your account.',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: AppColors.surfaceVariant,
                  colorText: AppColors.textDark,
                );
              },
              icon: const Icon(Icons.delete_outline, size: 18),
              label: const Text('Delete Account'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Build ───────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(title: 'Settings'),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionHeader('ACCOUNT'),
            _buildAccountCard(),
            _sectionHeader('PREFERENCES'),
            _buildPreferencesCard(),
            _sectionHeader('ABOUT'),
            _buildAboutCard(),
            const SizedBox(height: 28),
            _buildDangerZone(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
