import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:smartage/theme/app_theme.dart';
import 'package:smartage/utils/age_calculator.dart';
import 'package:smartage/widgets/premium_widgets.dart';

class DateDifferenceScreen extends ConsumerStatefulWidget {
  const DateDifferenceScreen({super.key});

  @override
  ConsumerState<DateDifferenceScreen> createState() =>
      _DateDifferenceScreenState();
}

class _DateDifferenceScreenState extends ConsumerState<DateDifferenceScreen> {
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();
  Map<String, int>? _result;

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  void _swapDates() {
    HapticFeedback.lightImpact();
    setState(() {
      final temp = _startDate;
      _startDate = _endDate;
      _endDate = temp;
    });
  }

  void _calculate() {
    final result = AgeCalculator.calculateAge(_startDate, _endDate);
    setState(() => _result = result);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Date Difference')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppTheme.spacingMd,
          AppTheme.spacingSm,
          AppTheme.spacingMd,
          AppTheme.spacingXxl,
        ),
        children: [
          Text(
            'Compare two dates and get the exact time between them.',
            style: GoogleFonts.inter(
              fontSize: 13.5,
              height: 1.5,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppTheme.spacingLg),

          // Date pair with floating swap control
          Stack(
            alignment: Alignment.center,
            children: [
              Column(
                children: [
                  PremiumDateTile(
                    label: 'From',
                    date: _startDate,
                    icon: Icons.flight_takeoff_rounded,
                    onTap: () => _selectDate(context, true),
                  ),
                  const SizedBox(height: 14),
                  PremiumDateTile(
                    label: 'To',
                    date: _endDate,
                    icon: Icons.flag_rounded,
                    color: AppTheme.secondaryColor,
                    onTap: () => _selectDate(context, false),
                  ),
                ],
              ),
              Positioned(
                right: 32,
                child: ScaleTap(
                  onTap: _swapDates,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: AppTheme.brandGradient,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: theme.colorScheme.surface,
                        width: 3,
                      ),
                      boxShadow: AppTheme.glowShadow(AppTheme.primaryColor),
                    ),
                    child: const Icon(
                      Icons.swap_vert_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingLg),

          PremiumButton(
            label: 'Calculate Difference',
            icon: Icons.swap_vert_rounded,
            onPressed: _calculate,
          ),

          if (_result != null) ...[
            const SizedBox(height: AppTheme.spacingXl),
            _buildResults(theme),
          ],
        ],
      ),
    );
  }

  Widget _buildResults(ThemeData theme) {
    final result = _result!;
    final fmt = NumberFormat.decimalPattern();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Hero: total duration
        PremiumCard(
          gradient: AppTheme.heroGradient,
          hasBorder: false,
          padding: const EdgeInsets.all(AppTheme.spacingLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'TOTAL DURATION',
                style: GoogleFonts.inter(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    fmt.format(result['totalDays']),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 44,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.05,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Text(
                      'days',
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${DateFormat('MMM d, yyyy').format(_startDate)}  →  ${DateFormat('MMM d, yyyy').format(_endDate)}',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTheme.spacingLg),

        const PremiumSectionHeader(title: 'Breakdown'),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 0.92,
          children: [
            PremiumResultCard(
              icon: Icons.calendar_today_rounded,
              label: 'Years',
              value: '${result['years']}',
              color: AppTheme.primaryColor,
              index: 0,
            ),
            PremiumResultCard(
              icon: Icons.calendar_month_rounded,
              label: 'Months',
              value: '${result['months']}',
              color: AppTheme.secondaryColor,
              index: 1,
            ),
            PremiumResultCard(
              icon: Icons.view_week_rounded,
              label: 'Weeks',
              value: '${result['weeks']}',
              color: AppTheme.tealColor,
              index: 2,
            ),
            PremiumResultCard(
              icon: Icons.today_rounded,
              label: 'Days',
              value: '${result['days']}',
              color: AppTheme.tertiaryColor,
              index: 3,
            ),
            PremiumResultCard(
              icon: Icons.schedule_rounded,
              label: 'Hours',
              value: fmt.format(result['hours']),
              color: AppTheme.warningColor,
              index: 4,
            ),
            PremiumResultCard(
              icon: Icons.timelapse_rounded,
              label: 'Minutes',
              value: fmt.format(result['minutes']),
              color: AppTheme.orangeColor,
              index: 5,
            ),
          ],
        ),
      ],
    );
  }
}
