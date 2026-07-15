import 'dart:io';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:smartage/core/constants.dart';
import 'package:smartage/providers/theme_provider.dart';
import 'package:smartage/services/hive_service.dart';
import 'package:smartage/services/notification_service.dart';
import 'package:smartage/theme/app_theme.dart';
import 'package:smartage/widgets/app_logo.dart';
import 'package:smartage/widgets/premium_widgets.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settings = ref.watch(themeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppTheme.spacingMd,
          AppTheme.spacingSm,
          AppTheme.spacingMd,
          AppTheme.spacingXxl,
        ),
        children: [
          // Brand header
          PremiumCard(
            gradient: AppTheme.heroGradient,
            hasBorder: false,
            padding: const EdgeInsets.all(AppTheme.spacingLg),
            child: Row(
              children: [
                const AppLogoMark(size: 60, withShadow: false),
                const SizedBox(width: AppTheme.spacingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Smart Age',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Version ${AppConstants.appVersion} · Offline first',
                        style: GoogleFonts.inter(
                          fontSize: 12.5,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spacingLg),

          // Shortcuts
          const PremiumSectionHeader(title: 'Your Data'),
          PremiumCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacingMd,
              vertical: 6,
            ),
            child: Column(
              children: [
                _tile(
                  icon: Icons.history_rounded,
                  color: AppTheme.primaryColor,
                  title: 'History',
                  subtitle: 'All past calculations',
                  onTap: () => context.push('/history'),
                ),
                const Divider(),
                _tile(
                  icon: Icons.favorite_rounded,
                  color: AppTheme.tertiaryColor,
                  title: 'Favorites',
                  subtitle: 'Saved calculations',
                  onTap: () => context.push('/favorites'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spacingLg),

          // Appearance
          const PremiumSectionHeader(title: 'Appearance'),
          PremiumCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacingMd,
              vertical: 6,
            ),
            child: SwitchListTile(
              title: const Text('Dark mode'),
              subtitle: const Text('Easier on the eyes at night'),
              secondary: IconBadge(
                icon: settings.isDarkMode
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_rounded,
                color: AppTheme.secondaryColor,
                size: 42,
                filled: false,
              ),
              value: settings.isDarkMode,
              onChanged: (_) => ref.read(themeProvider.notifier).toggleTheme(),
              contentPadding: EdgeInsets.zero,
            ),
          ),
          const SizedBox(height: AppTheme.spacingLg),

          // Notifications
          const PremiumSectionHeader(title: 'Notifications'),
          PremiumCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacingMd,
              vertical: 6,
            ),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Birthday reminders'),
                  subtitle: const Text('Notify me about upcoming birthdays'),
                  secondary: const IconBadge(
                    icon: Icons.notifications_active_rounded,
                    color: AppTheme.warningColor,
                    size: 42,
                    filled: false,
                  ),
                  value: settings.birthdayReminders,
                  onChanged: (value) {
                    ref
                        .read(themeProvider.notifier)
                        .setBirthdayReminders(value);
                    if (value) {
                      NotificationService.requestPermission();
                    } else {
                      NotificationService.cancelAllNotifications();
                    }
                  },
                  contentPadding: EdgeInsets.zero,
                ),
                if (settings.birthdayReminders) ...[
                  const Divider(),
                  SwitchListTile(
                    title: const Text('7 days before'),
                    value: settings.remind7DaysBefore,
                    onChanged: (value) => ref
                        .read(themeProvider.notifier)
                        .setRemind7DaysBefore(value),
                    contentPadding: const EdgeInsets.only(left: 54),
                  ),
                  SwitchListTile(
                    title: const Text('1 day before'),
                    value: settings.remind1DayBefore,
                    onChanged: (value) => ref
                        .read(themeProvider.notifier)
                        .setRemind1DayBefore(value),
                    contentPadding: const EdgeInsets.only(left: 54),
                  ),
                  SwitchListTile(
                    title: const Text('On the birthday'),
                    value: settings.remindOnBirthday,
                    onChanged: (value) => ref
                        .read(themeProvider.notifier)
                        .setRemindOnBirthday(value),
                    contentPadding: const EdgeInsets.only(left: 54),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spacingLg),

          // Backup
          const PremiumSectionHeader(title: 'Backup'),
          PremiumCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacingMd,
              vertical: 6,
            ),
            child: Column(
              children: [
                _tile(
                  icon: Icons.cloud_upload_outlined,
                  color: AppTheme.tealColor,
                  title: 'Export backup',
                  subtitle: 'Share all data as a file',
                  onTap: () async {
                    final backup = await HiveService.createBackup();
                    final dir = await getApplicationDocumentsDirectory();
                    final file = File('${dir.path}/smartage_backup.json');
                    await file.writeAsString(backup);
                    await Share.shareXFiles(
                      [XFile(file.path)],
                      text: 'Smart Age backup',
                    );
                  },
                ),
                const Divider(),
                _tile(
                  icon: Icons.cloud_download_outlined,
                  color: AppTheme.infoColor,
                  title: 'Restore backup',
                  subtitle: 'Import from a backup file',
                  onTap: () => _restoreBackup(context, ref),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spacingLg),

          // About
          const PremiumSectionHeader(title: 'About'),
          PremiumCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacingMd,
              vertical: 6,
            ),
            child: Column(
              children: [
                _tile(
                  icon: Icons.star_rounded,
                  color: AppTheme.warningColor,
                  title: 'Rate the app',
                  subtitle: 'Enjoying Smart Age? Leave a review',
                  onTap: () async {
                    final market = Uri.parse(
                        'market://details?id=${AppConstants.packageId}');
                    if (await canLaunchUrl(market)) {
                      await launchUrl(market);
                    } else {
                      await launchUrl(
                        Uri.parse(AppConstants.playStoreUrl),
                        mode: LaunchMode.externalApplication,
                      );
                    }
                  },
                ),
                const Divider(),
                _tile(
                  icon: Icons.ios_share_rounded,
                  color: AppTheme.secondaryColor,
                  title: 'Share with friends',
                  subtitle: 'Spread the word',
                  onTap: () {
                    Share.share(
                      'Check out Smart Age — a beautiful age calculator & birthday tracker!\n${AppConstants.playStoreUrl}',
                    );
                  },
                ),
                const Divider(),
                _tile(
                  icon: Icons.privacy_tip_outlined,
                  color: AppTheme.successColor,
                  title: 'Privacy policy',
                  onTap: () async {
                    final uri = Uri.parse(AppConstants.privacyPolicyUrl);
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(uri);
                    }
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const IconBadge(
                    icon: Icons.verified_outlined,
                    color: AppTheme.primaryColor,
                    size: 42,
                    filled: false,
                  ),
                  title: const Text('Version'),
                  trailing: Text(
                    'v${AppConstants.appVersion}',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  contentPadding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spacingLg),

          Center(
            child: Text(
              'Made with ❤ — your data never leaves your device',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _restoreBackup(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    const typeGroup = XTypeGroup(label: 'Smart Age backup', extensions: ['json']);
    final file = await openFile(acceptedTypeGroups: const [typeGroup]);
    if (file == null) return;

    try {
      final content = await file.readAsString();
      final ok = await HiveService.restoreBackup(content);
      if (ok) {
        // Re-create the settings notifier so restored preferences apply
        ref.invalidate(themeProvider);
        messenger.showSnackBar(
          const SnackBar(content: Text('Backup restored successfully ✅')),
        );
      } else {
        messenger.showSnackBar(
          const SnackBar(
              content: Text("This doesn't look like a Smart Age backup file")),
        );
      }
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not read the selected file')),
      );
    }
  }

  Widget _tile({
    required IconData icon,
    required Color color,
    required String title,
    String? subtitle,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: IconBadge(icon: icon, color: color, size: 42, filled: false),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
    );
  }
}
