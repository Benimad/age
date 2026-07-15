import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:smartage/models/calculation_result.dart';
import 'package:smartage/models/family_profile.dart';
import 'package:smartage/repositories/calculation_repository.dart';
import 'package:smartage/repositories/profile_repository.dart';
import 'package:smartage/theme/app_theme.dart';
import 'package:smartage/widgets/app_logo.dart';
import 'package:smartage/widgets/banner_ad_widget.dart';
import 'package:smartage/widgets/premium_widgets.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  List<CalculationResult> _history = [];
  List<CalculationResult> _favorites = [];
  List<FamilyProfile> _profiles = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final history = await CalculationRepository.getHistory();
    final favorites = await CalculationRepository.getFavorites();
    final profiles = await ProfileRepository.getProfiles();
    if (mounted) {
      setState(() {
        _history = history;
        _favorites = favorites;
        _profiles = profiles;
      });
    }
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final upcoming = [..._profiles]
      ..sort((a, b) =>
          _daysUntilBirthday(a.birthday).compareTo(_daysUntilBirthday(b.birthday)));

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: FadeSlideIn(
                beginOffset: const Offset(0, -0.04),
                child: _HeroHeader(upcoming: upcoming),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.spacingMd,
                AppTheme.spacingLg,
                AppTheme.spacingMd,
                120,
              ),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Quick actions
                  FadeSlideIn(
                    delayMs: 80,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const PremiumSectionHeader(title: 'Tools'),
                        _buildQuickActions(context),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingLg),

                  // Live stats
                  FadeSlideIn(delayMs: 160, child: _buildStatsRow(theme)),
                  const SizedBox(height: AppTheme.spacingLg),

                  // Upcoming birthdays
                  FadeSlideIn(
                    delayMs: 240,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PremiumSectionHeader(
                          title: 'Upcoming Birthdays',
                          actionLabel: 'See all',
                          onAction: () => context.go('/family-profiles'),
                        ),
                        _buildUpcomingBirthdays(context, theme, upcoming),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingLg),

                  // Recent calculations
                  FadeSlideIn(
                    delayMs: 320,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PremiumSectionHeader(
                          title: 'Recent Calculations',
                          actionLabel: 'History',
                          onAction: () => context.push('/history'),
                        ),
                        _buildRecentCalculations(context, theme),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingLg),

                  const Center(child: BannerAdWidget()),
                ]),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/age-calculator'),
        icon: const Icon(Icons.calculate_rounded),
        label: const Text('Calculate'),
      ),
    );
  }

  // ── Quick actions ─────────────────────────────────────────────
  Widget _buildQuickActions(BuildContext context) {
    const actions = [
      (
        icon: Icons.calculate_rounded,
        title: 'Age Calculator',
        subtitle: 'Exact age & zodiac',
        color: AppTheme.primaryColor,
        route: '/age-calculator',
      ),
      (
        icon: Icons.hourglass_top_rounded,
        title: 'Countdown',
        subtitle: 'Next birthday timer',
        color: AppTheme.secondaryColor,
        route: '/birthday-countdown',
      ),
      (
        icon: Icons.swap_vert_rounded,
        title: 'Date Difference',
        subtitle: 'Between two dates',
        color: AppTheme.tealColor,
        route: '/date-difference',
      ),
      (
        icon: Icons.people_rounded,
        title: 'Family',
        subtitle: 'Profiles & reminders',
        color: AppTheme.orangeColor,
        route: '/family-profiles',
      ),
    ];

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.55,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: actions.length,
      itemBuilder: (context, index) {
        final action = actions[index];
        return _QuickActionCard(
          icon: action.icon,
          title: action.title,
          subtitle: action.subtitle,
          color: action.color,
          onTap: () {
            if (action.route == '/date-difference') {
              context.push(action.route);
            } else {
              context.go(action.route);
            }
          },
        );
      },
    );
  }

  // ── Stats ─────────────────────────────────────────────────────
  Widget _buildStatsRow(ThemeData theme) {
    final stats = [
      (
        icon: Icons.functions_rounded,
        value: '${_history.length}',
        label: 'Calculations',
        color: AppTheme.primaryColor,
      ),
      (
        icon: Icons.people_rounded,
        value: '${_profiles.length}',
        label: 'Profiles',
        color: AppTheme.secondaryColor,
      ),
      (
        icon: Icons.favorite_rounded,
        value: '${_favorites.length}',
        label: 'Favorites',
        color: AppTheme.tertiaryColor,
      ),
    ];

    return Row(
      children: [
        for (var i = 0; i < stats.length; i++) ...[
          if (i > 0) const SizedBox(width: 12),
          Expanded(
            child: PremiumCard(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              child: Column(
                children: [
                  IconBadge(
                    icon: stats[i].icon,
                    color: stats[i].color,
                    size: 40,
                  ),
                  const SizedBox(height: 10),
                  CountUpText(
                    value: int.tryParse(stats[i].value) ?? 0,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    stats[i].label,
                    style: GoogleFonts.inter(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  // ── Upcoming birthdays ────────────────────────────────────────
  Widget _buildUpcomingBirthdays(
      BuildContext context, ThemeData theme, List<FamilyProfile> upcoming) {
    if (upcoming.isEmpty) {
      return PremiumCard(
        onTap: () => context.go('/family-profiles'),
        padding: const EdgeInsets.all(AppTheme.spacingLg),
        child: Row(
          children: [
            const IconBadge(
              icon: Icons.cake_rounded,
              color: AppTheme.secondaryColor,
              size: 48,
              filled: false,
            ),
            const SizedBox(width: AppTheme.spacingMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'No birthdays tracked yet',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Add family members to never miss a birthday',
                    style: GoogleFonts.inter(
                      fontSize: 12.5,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.add_circle_rounded,
              color: AppTheme.primaryColor.withValues(alpha: 0.8),
              size: 26,
            ),
          ],
        ),
      );
    }

    return PremiumCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingMd,
        vertical: AppTheme.spacingSm,
      ),
      child: Column(
        children: [
          for (var i = 0; i < upcoming.length && i < 3; i++) ...[
            if (i > 0) const Divider(),
            _BirthdayRow(
              profile: upcoming[i],
              daysUntil: _daysUntilBirthday(upcoming[i].birthday),
            ),
          ],
        ],
      ),
    );
  }

  // ── Recent calculations ───────────────────────────────────────
  Widget _buildRecentCalculations(BuildContext context, ThemeData theme) {
    if (_history.isEmpty) {
      return PremiumCard(
        onTap: () => context.go('/age-calculator'),
        padding: const EdgeInsets.all(AppTheme.spacingLg),
        child: Row(
          children: [
            const IconBadge(
              icon: Icons.history_rounded,
              color: AppTheme.primaryColor,
              size: 48,
              filled: false,
            ),
            const SizedBox(width: AppTheme.spacingMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'No calculations yet',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Tap to calculate your first age',
                    style: GoogleFonts.inter(
                      fontSize: 12.5,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_rounded,
              color: theme.colorScheme.onSurfaceVariant,
              size: 20,
            ),
          ],
        ),
      );
    }

    return PremiumCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingMd,
        vertical: AppTheme.spacingSm,
      ),
      child: Column(
        children: [
          for (var i = 0; i < _history.length && i < 3; i++) ...[
            if (i > 0) const Divider(),
            _RecentCalcRow(item: _history[i]),
          ],
        ],
      ),
    );
  }
}

// ============================================================
// Hero header
// ============================================================
class _HeroHeader extends StatelessWidget {
  final List<FamilyProfile> upcoming;

  const _HeroHeader({required this.upcoming});

  int _daysUntilBirthday(DateTime birthday) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    var next = DateTime(now.year, birthday.month, birthday.day);
    if (next.isBefore(today)) {
      next = DateTime(now.year + 1, birthday.month, birthday.day);
    }
    return next.difference(today).inDays;
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final hour = now.hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';

    final nextUp = upcoming.isNotEmpty ? upcoming.first : null;
    final nextDays = nextUp != null ? _daysUntilBirthday(nextUp.birthday) : 0;

    return Container(
      decoration: const BoxDecoration(
        gradient: AppTheme.heroGradient,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(AppTheme.radiusXLarge),
        ),
      ),
      padding: EdgeInsets.only(
        top: MediaQuery.paddingOf(context).top + 20,
        left: AppTheme.spacingLg,
        right: AppTheme.spacingLg,
        bottom: AppTheme.spacingLg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      greeting,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withValues(alpha: 0.75),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('EEEE, MMMM d').format(now),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.4,
                      ),
                    ),
                  ],
                ),
              ),
              const AppLogoMark(size: 48, withShadow: false),
            ],
          ),
          const SizedBox(height: AppTheme.spacingLg),

          // Highlight chip: next birthday or a friendly nudge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.18),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  nextUp != null
                      ? Icons.cake_rounded
                      : Icons.auto_awesome_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    nextUp != null
                        ? (nextDays == 0
                            ? "It's ${nextUp.name}'s birthday today! 🎉"
                            : "${nextUp.name}'s birthday in $nextDays day${nextDays == 1 ? '' : 's'}")
                        : 'Track ages, birthdays & special dates',
                    style: GoogleFonts.inter(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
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
// Quick action card
// ============================================================
class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ScaleTap(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          border: Border.all(color: theme.colorScheme.outline, width: 1),
          boxShadow: AppTheme.softShadow(theme.brightness),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconBadge(icon: icon, color: color, size: 38),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// Birthday row
// ============================================================
class _BirthdayRow extends StatelessWidget {
  final FamilyProfile profile;
  final int daysUntil;

  const _BirthdayRow({required this.profile, required this.daysUntil});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isToday = daysUntil == 0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          PremiumAvatar(initials: profile.name, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.name,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  DateFormat('MMMM d').format(profile.birthday),
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          PremiumBadge(
            label: isToday ? 'Today 🎉' : 'in $daysUntil d',
            color: isToday ? AppTheme.successColor : AppTheme.primaryColor,
            icon: isToday ? null : Icons.hourglass_bottom_rounded,
          ),
        ],
      ),
    );
  }
}

// ============================================================
// Recent calculation row
// ============================================================
class _RecentCalcRow extends StatelessWidget {
  final CalculationResult item;

  const _RecentCalcRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          const IconBadge(
            icon: Icons.calculate_rounded,
            color: AppTheme.primaryColor,
            size: 44,
            filled: false,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name?.isNotEmpty == true ? item.name! : 'Age calculation',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  DateFormat('MMM d, yyyy').format(item.createdAt),
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          PremiumBadge(
            label: '${item.years}y ${item.months}m',
            color: AppTheme.secondaryColor,
          ),
        ],
      ),
    );
  }
}
