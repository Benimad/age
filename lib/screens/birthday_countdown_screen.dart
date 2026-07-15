import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:smartage/core/demo_data.dart';
import 'package:smartage/theme/app_theme.dart';
import 'package:smartage/utils/age_calculator.dart';
import 'package:smartage/widgets/premium_widgets.dart';

class BirthdayCountdownScreen extends ConsumerStatefulWidget {
  const BirthdayCountdownScreen({super.key});

  @override
  ConsumerState<BirthdayCountdownScreen> createState() =>
      _BirthdayCountdownScreenState();
}

class _BirthdayCountdownScreenState
    extends ConsumerState<BirthdayCountdownScreen> {
  // In demo (screenshot) builds start with a birthday 24 days away;
  // otherwise default to today until the user picks a date.
  DateTime _birthDate = DemoData.enabled
      ? DateTime(1995).copyWith(
          month: DateTime.now().add(const Duration(days: 24)).month,
          day: DateTime.now().add(const Duration(days: 24)).day,
        )
      : DateTime.now();
  Timer? _timer;
  Duration _remaining = Duration.zero;
  bool _isBirthday = false;

  @override
  void initState() {
    super.initState();
    _updateCountdown();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateCountdown();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _updateCountdown() {
    final nextBirthday = AgeCalculator.getNextBirthday(_birthDate);
    final now = DateTime.now();
    final remaining = nextBirthday.difference(now);
    setState(() {
      _remaining = remaining;
      _isBirthday = remaining.inDays == 0 &&
          remaining.inHours == 0 &&
          remaining.inMinutes < 1;
    });
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _birthDate = picked);
      _updateCountdown();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final days = _remaining.inDays;
    final hours = _remaining.inHours % 24;
    final minutes = _remaining.inMinutes % 60;
    final seconds = _remaining.inSeconds % 60;
    final year = DateTime.now().year;
    final isLeap = (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
    final totalDaysInYear = isLeap ? 366 : 365;
    final progress = days > 0
        ? 1.0 - (days / totalDaysInYear).clamp(0.0, 1.0)
        : _isBirthday
            ? 1.0
            : 0.99;

    return Scaffold(
      appBar: AppBar(title: const Text('Birthday Countdown')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppTheme.spacingMd,
          AppTheme.spacingSm,
          AppTheme.spacingMd,
          AppTheme.spacingXxl,
        ),
        children: [
          PremiumDateTile(
            label: 'Birthday',
            date: _birthDate,
            icon: Icons.cake_rounded,
            onTap: _selectDate,
            subtitle: 'Tap to change',
          ),
          const SizedBox(height: AppTheme.spacingLg),

          if (!_isBirthday)
            _buildCountdown(theme, days, hours, minutes, seconds, progress)
          else
            _buildCelebration(theme),

          const SizedBox(height: AppTheme.spacingLg),

          const PremiumSectionHeader(title: 'Details'),
          PremiumCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacingLg,
              vertical: AppTheme.spacingSm,
            ),
            child: Column(
              children: [
                PremiumInfoRow(
                  label: 'Next birthday',
                  value: DateFormat('MMMM d, yyyy')
                      .format(AgeCalculator.getNextBirthday(_birthDate)),
                  icon: Icons.celebration_outlined,
                  valueColor: AppTheme.primaryColor,
                ),
                const Divider(),
                PremiumInfoRow(
                  label: 'Falls on a',
                  value: DateFormat('EEEE')
                      .format(AgeCalculator.getNextBirthday(_birthDate)),
                  icon: Icons.event_outlined,
                ),
                const Divider(),
                PremiumInfoRow(
                  label: 'Total hours',
                  value:
                      NumberFormat.decimalPattern().format(_remaining.inHours),
                  icon: Icons.schedule_rounded,
                ),
                const Divider(),
                PremiumInfoRow(
                  label: 'Total minutes',
                  value: NumberFormat.decimalPattern()
                      .format(_remaining.inMinutes),
                  icon: Icons.timelapse_rounded,
                ),
                const Divider(),
                PremiumInfoRow(
                  label: 'Weeks remaining',
                  value: '${(days / 7).floor()}',
                  icon: Icons.view_week_outlined,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountdown(
    ThemeData theme,
    int days,
    int hours,
    int minutes,
    int seconds,
    double progress,
  ) {
    return PremiumCard(
      padding: const EdgeInsets.symmetric(
        vertical: AppTheme.spacingXl,
        horizontal: AppTheme.spacingLg,
      ),
      child: Column(
        children: [
          SizedBox(
            width: 230,
            height: 230,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(230, 230),
                  painter: _RingPainter(
                    progress: 1.0,
                    color: theme.colorScheme.surfaceContainerHighest,
                    strokeWidth: 14,
                  ),
                ),
                CustomPaint(
                  size: const Size(230, 230),
                  painter: _RingPainter(
                    progress: progress,
                    strokeWidth: 14,
                    useGradient: true,
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$days',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 58,
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.onSurface,
                        height: 1.05,
                        letterSpacing: -1.5,
                      ),
                    ),
                    Text(
                      days == 1 ? 'DAY LEFT' : 'DAYS LEFT',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.6,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spacingXl),
          Row(
            children: [
              _timeBlock(theme, hours, 'HOURS', AppTheme.primaryColor),
              const SizedBox(width: 10),
              _timeBlock(theme, minutes, 'MINUTES', AppTheme.secondaryColor),
              const SizedBox(width: 10),
              _timeBlock(theme, seconds, 'SECONDS', AppTheme.tertiaryColor),
            ],
          ),
        ],
      ),
    );
  }

  Widget _timeBlock(ThemeData theme, int value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          border: Border.all(color: color.withValues(alpha: 0.16)),
        ),
        child: Column(
          children: [
            Text(
              value.toString().padLeft(2, '0'),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: color,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCelebration(ThemeData theme) {
    return PremiumCard(
      gradient: AppTheme.heroGradient,
      hasBorder: false,
      padding: const EdgeInsets.all(AppTheme.spacingXl),
      child: Column(
        children: [
          const PremiumConfetti(),
          const SizedBox(height: AppTheme.spacingMd),
          Text(
            '🎂',
            style: const TextStyle(fontSize: 56),
          ),
          const SizedBox(height: AppTheme.spacingMd),
          Text(
            'Happy Birthday!',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: AppTheme.spacingSm),
          Text(
            'Wishing you a fantastic day filled with joy!',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.85),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color? color;
  final double strokeWidth;
  final bool useGradient;

  _RingPainter({
    required this.progress,
    this.color,
    required this.strokeWidth,
    this.useGradient = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final paint = Paint()
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    if (useGradient) {
      paint.shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 3 * math.pi / 2,
        colors: const [
          AppTheme.primaryColor,
          AppTheme.secondaryColor,
          Color(0xFFA855F7),
          AppTheme.primaryColor,
        ],
        transform: const GradientRotation(-math.pi / 2),
      ).createShader(rect);
    } else {
      paint.color = color!;
    }

    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * progress, false, paint);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.useGradient != useGradient;
}
