import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:smartage/models/family_profile.dart';
import 'package:smartage/repositories/profile_repository.dart';
import 'package:smartage/services/notification_service.dart';
import 'package:smartage/theme/app_theme.dart';
import 'package:smartage/widgets/premium_widgets.dart';

class FamilyProfilesScreen extends ConsumerStatefulWidget {
  const FamilyProfilesScreen({super.key});

  @override
  ConsumerState<FamilyProfilesScreen> createState() =>
      _FamilyProfilesScreenState();
}

class _FamilyProfilesScreenState extends ConsumerState<FamilyProfilesScreen> {
  List<FamilyProfile> _profiles = [];
  List<FamilyProfile> _filteredProfiles = [];
  bool _isLoading = true;
  bool _isGridView = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadProfiles();
  }

  Future<void> _loadProfiles() async {
    final profiles = await ProfileRepository.getProfiles();
    if (mounted) {
      setState(() {
        _profiles = profiles;
        _filteredProfiles = _applyFilter(profiles, _searchQuery);
        _isLoading = false;
      });
    }
  }

  List<FamilyProfile> _applyFilter(List<FamilyProfile> source, String query) {
    if (query.isEmpty) return source;
    return source
        .where((p) => p.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  void _filterProfiles(String query) {
    setState(() {
      _searchQuery = query;
      _filteredProfiles = _applyFilter(_profiles, query);
    });
  }

  Future<void> _addProfile() async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => const _ProfileSheet(),
    );

    if (result != null) {
      final profile = FamilyProfile(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: result['name'],
        birthday: result['birthday'],
        gender: result['gender'],
        notes: result['notes'],
      );

      await ProfileRepository.saveProfile(profile);

      if (result['enableReminders']) {
        await NotificationService.requestPermission();
        for (final daysBefore in [7, 1, 0]) {
          await NotificationService.scheduleBirthdayNotification(
            profileName: profile.name,
            birthday: profile.birthday,
            daysBefore: daysBefore,
            notificationId: '${profile.id}_$daysBefore',
          );
        }
      }

      _loadProfiles();
    }
  }

  Future<void> _deleteProfile(FamilyProfile profile) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete profile?'),
        content: Text(
            "${profile.name}'s profile and birthday reminders will be removed."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ProfileRepository.deleteProfile(profile.id);
      for (final suffix in ['7', '1', '0']) {
        await NotificationService.cancelNotification('${profile.id}_$suffix');
      }
      _loadProfiles();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Family'),
        actions: [
          IconButton(
            icon: Icon(
              _isGridView
                  ? Icons.view_agenda_outlined
                  : Icons.grid_view_rounded,
            ),
            onPressed: () => setState(() => _isGridView = !_isGridView),
            tooltip: _isGridView ? 'List view' : 'Grid view',
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.spacingMd,
              AppTheme.spacingXs,
              AppTheme.spacingMd,
              AppTheme.spacingSm,
            ),
            child: PremiumTextField(
              hint: 'Search family members…',
              prefixIcon: Icons.search_rounded,
              suffixIcon: _searchQuery.isNotEmpty ? Icons.close_rounded : null,
              onSuffixTap: () => _filterProfiles(''),
              onChanged: _filterProfiles,
            ),
          ),
          Expanded(
            child: _isLoading
                ? const _LoadingGrid()
                : _filteredProfiles.isEmpty
                    ? PremiumEmptyState(
                        icon: Icons.diversity_1_rounded,
                        title: _searchQuery.isEmpty
                            ? 'No family members yet'
                            : 'No matches found',
                        subtitle: _searchQuery.isEmpty
                            ? 'Add the people you love and never\nmiss a birthday again'
                            : 'Try a different name',
                        actionLabel:
                            _searchQuery.isEmpty ? 'Add Someone' : null,
                        onAction: _searchQuery.isEmpty ? _addProfile : null,
                      )
                    : _isGridView
                        ? _buildGridView(theme)
                        : _buildListView(theme),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addProfile,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add'),
      ),
    );
  }

  Widget _buildListView(ThemeData theme) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.spacingMd,
        AppTheme.spacingSm,
        AppTheme.spacingMd,
        120,
      ),
      itemCount: _filteredProfiles.length,
      itemBuilder: (context, index) {
        final profile = _filteredProfiles[index];
        return _ProfileListCard(
          profile: profile,
          onDelete: () => _deleteProfile(profile),
        );
      },
    );
  }

  Widget _buildGridView(ThemeData theme) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.spacingMd,
        AppTheme.spacingSm,
        AppTheme.spacingMd,
        120,
      ),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.88,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: _filteredProfiles.length,
      itemBuilder: (context, index) {
        final profile = _filteredProfiles[index];
        return _ProfileGridCard(
          profile: profile,
          onDelete: () => _deleteProfile(profile),
        );
      },
    );
  }
}

// ============================================================
// Helpers
// ============================================================
int _ageOf(DateTime birthday) {
  final now = DateTime.now();
  var age = now.year - birthday.year;
  if (now.month < birthday.month ||
      (now.month == birthday.month && now.day < birthday.day)) {
    age--;
  }
  return age;
}

int _daysUntilBirthday(DateTime birthday) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  var next = DateTime(now.year, birthday.month, birthday.day);
  if (next.isBefore(today)) {
    next = DateTime(now.year + 1, birthday.month, birthday.day);
  }
  return next.difference(today).inDays;
}

// ============================================================
// List card
// ============================================================
class _ProfileListCard extends StatelessWidget {
  final FamilyProfile profile;
  final VoidCallback onDelete;

  const _ProfileListCard({required this.profile, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final age = _ageOf(profile.birthday);
    final daysUntil = _daysUntilBirthday(profile.birthday);
    final isToday = daysUntil == 0;

    return PremiumCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      child: Row(
        children: [
          PremiumAvatar(initials: profile.name, size: 52),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.name,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  '${DateFormat('MMM d, yyyy').format(profile.birthday)} · $age yrs',
                  style: GoogleFonts.inter(
                    fontSize: 12.5,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (daysUntil <= 30) ...[
                  const SizedBox(height: 6),
                  PremiumBadge(
                    label: isToday ? 'Birthday today! 🎉' : 'in $daysUntil days',
                    color: isToday
                        ? AppTheme.successColor
                        : AppTheme.primaryColor,
                    icon: isToday ? null : Icons.cake_outlined,
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline_rounded),
            color: theme.colorScheme.onSurfaceVariant,
            tooltip: 'Delete',
          ),
        ],
      ),
    );
  }
}

// ============================================================
// Grid card
// ============================================================
class _ProfileGridCard extends StatelessWidget {
  final FamilyProfile profile;
  final VoidCallback onDelete;

  const _ProfileGridCard({required this.profile, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final age = _ageOf(profile.birthday);
    final daysUntil = _daysUntilBirthday(profile.birthday);

    return PremiumCard(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      child: Stack(
        children: [
          Align(
            alignment: Alignment.topRight,
            child: ScaleTap(
              onTap: onDelete,
              child: Icon(
                Icons.close_rounded,
                size: 18,
                color: theme.colorScheme.onSurfaceVariant
                    .withValues(alpha: 0.6),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                PremiumAvatar(initials: profile.name, size: 60),
                const SizedBox(height: 12),
                Text(
                  profile.name,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  '$age years old',
                  style: GoogleFonts.inter(
                    fontSize: 12.5,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                PremiumBadge(
                  label: daysUntil == 0 ? 'Today 🎉' : 'in $daysUntil d',
                  color: daysUntil == 0
                      ? AppTheme.successColor
                      : AppTheme.primaryColor,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// Loading skeleton
// ============================================================
class _LoadingGrid extends StatelessWidget {
  const _LoadingGrid();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.88,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: 4,
      itemBuilder: (context, index) => const PremiumSkeletonCard(),
    );
  }
}

// ============================================================
// Add-profile bottom sheet
// ============================================================
class _ProfileSheet extends StatefulWidget {
  const _ProfileSheet();

  @override
  State<_ProfileSheet> createState() => _ProfileSheetState();
}

class _ProfileSheetState extends State<_ProfileSheet> {
  final _nameController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _birthday = DateTime.now().subtract(const Duration(days: 365 * 10));
  String _gender = 'Other';
  bool _enableReminders = true;

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppTheme.spacingLg,
          0,
          AppTheme.spacingLg,
          AppTheme.spacingLg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const IconBadge(
                  icon: Icons.person_add_alt_1_rounded,
                  color: AppTheme.primaryColor,
                  size: 44,
                ),
                const SizedBox(width: 12),
                Text(
                  'Add Family Member',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingLg),

            PremiumTextField(
              controller: _nameController,
              label: 'Full name *',
              hint: 'e.g. Sarah',
              prefixIcon: Icons.person_outline_rounded,
            ),
            const SizedBox(height: AppTheme.spacingMd),

            PremiumDateTile(
              label: 'Birthday',
              date: _birthday,
              icon: Icons.cake_rounded,
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _birthday,
                  firstDate: DateTime(1900),
                  lastDate: DateTime.now(),
                );
                if (picked != null) {
                  setState(() => _birthday = picked);
                }
              },
            ),
            const SizedBox(height: AppTheme.spacingMd),

            // Gender selector
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'Male',
                  label: Text('Male'),
                  icon: Icon(Icons.male_rounded),
                ),
                ButtonSegment(
                  value: 'Female',
                  label: Text('Female'),
                  icon: Icon(Icons.female_rounded),
                ),
                ButtonSegment(
                  value: 'Other',
                  label: Text('Other'),
                ),
              ],
              selected: {_gender},
              onSelectionChanged: (selection) =>
                  setState(() => _gender = selection.first),
              style: SegmentedButton.styleFrom(
                selectedBackgroundColor:
                    AppTheme.primaryColor.withValues(alpha: 0.14),
                selectedForegroundColor:
                    theme.brightness == Brightness.light
                        ? AppTheme.primaryDeep
                        : const Color(0xFFB9BCFF),
                side: BorderSide(color: theme.colorScheme.outline),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spacingMd),

            PremiumTextField(
              controller: _notesController,
              label: 'Notes (optional)',
              hint: 'Gift ideas, favorite cake…',
              prefixIcon: Icons.sticky_note_2_outlined,
              maxLines: 2,
            ),
            const SizedBox(height: AppTheme.spacingMd),

            // Reminders toggle
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacingMd,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                border: Border.all(
                  color: AppTheme.primaryColor.withValues(alpha: 0.12),
                ),
              ),
              child: SwitchListTile(
                title: const Text('Birthday reminders'),
                subtitle: const Text('7 days, 1 day before & on the day'),
                secondary: const Icon(
                  Icons.notifications_active_outlined,
                  color: AppTheme.primaryColor,
                ),
                value: _enableReminders,
                onChanged: (value) =>
                    setState(() => _enableReminders = value),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const SizedBox(height: AppTheme.spacingLg),

            Row(
              children: [
                Expanded(
                  child: PremiumButton(
                    label: 'Cancel',
                    onPressed: () => Navigator.pop(context),
                    isOutlined: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PremiumButton(
                    label: 'Save',
                    icon: Icons.check_rounded,
                    onPressed: () {
                      if (_nameController.text.trim().isEmpty) return;
                      Navigator.pop(context, {
                        'name': _nameController.text.trim(),
                        'birthday': _birthday,
                        'gender': _gender,
                        'notes': _notesController.text.trim(),
                        'enableReminders': _enableReminders,
                      });
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
