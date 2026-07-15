import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:smartage/models/calculation_result.dart';
import 'package:smartage/repositories/calculation_repository.dart';
import 'package:smartage/services/ad_service.dart';
import 'package:smartage/services/pdf_service.dart';
import 'package:smartage/theme/app_theme.dart';
import 'package:smartage/widgets/premium_widgets.dart';

class AgeCalculatorScreen extends ConsumerStatefulWidget {
  const AgeCalculatorScreen({super.key});

  @override
  ConsumerState<AgeCalculatorScreen> createState() =>
      _AgeCalculatorScreenState();
}

class _AgeCalculatorScreenState extends ConsumerState<AgeCalculatorScreen> {
  final _nameController = TextEditingController();
  DateTime _dateOfBirth =
      DateTime.now().subtract(const Duration(days: 365 * 25));
  DateTime _targetDate = DateTime.now();
  bool _useCustomTarget = false;
  CalculationResult? _result;
  bool _isCalculating = false;
  bool _isSaved = false;

  @override
  void initState() {
    super.initState();
    AdService.loadInterstitialAd();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isBirthDate) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isBirthDate ? _dateOfBirth : _targetDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (isBirthDate) {
          _dateOfBirth = picked;
        } else {
          _targetDate = picked;
        }
      });
    }
  }

  Future<void> _calculate() async {
    setState(() => _isCalculating = true);

    final result = CalculationRepository.calculate(
      dateOfBirth: _dateOfBirth,
      targetDate: _useCustomTarget ? _targetDate : null,
      name: _nameController.text.isNotEmpty ? _nameController.text : null,
    );

    await CalculationRepository.saveToHistory(result);
    await AdService.showInterstitialAd();

    if (mounted) {
      setState(() {
        _result = result;
        _isCalculating = false;
        _isSaved = false;
      });
    }
  }

  Future<void> _shareResult() async {
    if (_result == null) return;
    await PdfService.shareResult(_result!);
  }

  Future<void> _saveToFavorites() async {
    if (_result == null || _isSaved) return;
    await CalculationRepository.addToFavorites(_result!);
    if (mounted) {
      setState(() => _isSaved = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saved to favorites')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Age Calculator'),
        actions: [
          if (_result != null) ...[
            IconButton(
              icon: const Icon(Icons.ios_share_rounded),
              onPressed: _shareResult,
              tooltip: 'Share',
            ),
            const SizedBox(width: 4),
          ],
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppTheme.spacingMd,
          AppTheme.spacingSm,
          AppTheme.spacingMd,
          AppTheme.spacingXxl,
        ),
        children: [
          Text(
            'Enter a date of birth to get the exact age, next birthday, zodiac and more.',
            style: GoogleFonts.inter(
              fontSize: 13.5,
              height: 1.5,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppTheme.spacingLg),

          PremiumTextField(
            controller: _nameController,
            label: 'Name (optional)',
            hint: "Who is this for?",
            prefixIcon: Icons.person_outline_rounded,
          ),
          const SizedBox(height: AppTheme.spacingMd),

          PremiumDateTile(
            label: 'Date of birth',
            date: _dateOfBirth,
            icon: Icons.cake_rounded,
            onTap: () => _selectDate(context, true),
          ),
          const SizedBox(height: AppTheme.spacingMd),

          // Custom target date toggle
          PremiumCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacingMd,
              vertical: 6,
            ),
            child: SwitchListTile(
              title: const Text('Age at a specific date'),
              subtitle: const Text('Off = calculate age as of today'),
              value: _useCustomTarget,
              onChanged: (value) => setState(() => _useCustomTarget = value),
              contentPadding: EdgeInsets.zero,
              secondary: const IconBadge(
                icon: Icons.event_rounded,
                color: AppTheme.secondaryColor,
                size: 44,
                filled: false,
              ),
            ),
          ),

          if (_useCustomTarget) ...[
            const SizedBox(height: AppTheme.spacingMd),
            PremiumDateTile(
              label: 'Target date',
              date: _targetDate,
              icon: Icons.flag_rounded,
              color: AppTheme.secondaryColor,
              onTap: () => _selectDate(context, false),
            ),
          ],

          const SizedBox(height: AppTheme.spacingLg),

          PremiumButton(
            label: 'Calculate Age',
            icon: Icons.calculate_rounded,
            onPressed: _isCalculating ? null : _calculate,
            isLoading: _isCalculating,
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Hero result
        FadeSlideIn(
          beginOffset: const Offset(0, 0.08),
          child: PremiumCard(
          gradient: AppTheme.heroGradient,
          hasBorder: false,
          padding: const EdgeInsets.all(AppTheme.spacingLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    color: Colors.white.withValues(alpha: 0.85),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    result.name?.isNotEmpty == true
                        ? "${result.name}'s age".toUpperCase()
                        : 'EXACT AGE',
                    style: GoogleFonts.inter(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _heroNumber('${result.years}', 'years'),
                  const SizedBox(width: 18),
                  _heroNumber('${result.months}', 'months'),
                  const SizedBox(width: 18),
                  _heroNumber('${result.days}', 'days'),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cake_rounded,
                        color: Colors.white, size: 15),
                    const SizedBox(width: 8),
                    Text(
                      'Next birthday ${DateFormat('MMM d, yyyy').format(result.nextBirthday)}',
                      style: GoogleFonts.inter(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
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
        const SizedBox(height: AppTheme.spacingLg),

        // Breakdown grid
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
              icon: Icons.calendar_month_rounded,
              label: 'Months',
              value: _formatNum(result.months + result.years * 12),
              color: AppTheme.primaryColor,
              index: 0,
            ),
            PremiumResultCard(
              icon: Icons.view_week_rounded,
              label: 'Weeks',
              value: _formatNum(result.weeks),
              color: AppTheme.secondaryColor,
              index: 1,
            ),
            PremiumResultCard(
              icon: Icons.today_rounded,
              label: 'Days',
              value: _formatNum(result.days),
              color: AppTheme.tealColor,
              index: 2,
            ),
            PremiumResultCard(
              icon: Icons.schedule_rounded,
              label: 'Hours',
              value: _formatNum(result.hours),
              color: AppTheme.tertiaryColor,
              index: 3,
            ),
            PremiumResultCard(
              icon: Icons.timelapse_rounded,
              label: 'Minutes',
              value: _formatNum(result.minutes),
              color: AppTheme.warningColor,
              index: 4,
            ),
            PremiumResultCard(
              icon: Icons.bolt_rounded,
              label: 'Seconds',
              value: _formatNum(result.seconds),
              color: AppTheme.orangeColor,
              index: 5,
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spacingLg),

        // Birthday details
        const PremiumSectionHeader(title: 'Birthday Insights'),
        PremiumCard(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.spacingLg,
            vertical: AppTheme.spacingSm,
          ),
          child: Column(
            children: [
              PremiumInfoRow(
                label: 'Next birthday',
                value: DateFormat('MMM d, yyyy').format(result.nextBirthday),
                icon: Icons.cake_outlined,
                valueColor: AppTheme.primaryColor,
              ),
              const Divider(),
              PremiumInfoRow(
                label: 'Born on a',
                value: result.birthdayWeekday,
                icon: Icons.calendar_view_week_rounded,
              ),
              const Divider(),
              PremiumInfoRow(
                label: 'Leap year',
                value: result.isLeapYear ? 'Yes' : 'No',
                icon: Icons.event_repeat_rounded,
                valueColor: result.isLeapYear ? AppTheme.successColor : null,
              ),
              const Divider(),
              PremiumInfoRow(
                label: 'Zodiac sign',
                value: result.zodiacSign,
                icon: Icons.star_outline_rounded,
                valueColor: AppTheme.warningColor,
              ),
              const Divider(),
              PremiumInfoRow(
                label: 'Chinese zodiac',
                value: result.chineseZodiac,
                icon: Icons.pets_rounded,
              ),
              const Divider(),
              PremiumInfoRow(
                label: 'Birthstone',
                value: result.birthstone,
                icon: Icons.diamond_outlined,
              ),
              const Divider(),
              PremiumInfoRow(
                label: 'Birth flower',
                value: result.birthFlower,
                icon: Icons.local_florist_outlined,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTheme.spacingLg),

        Row(
          children: [
            Expanded(
              child: PremiumButton(
                label: 'Share',
                icon: Icons.ios_share_rounded,
                onPressed: _shareResult,
                isTonal: true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: PremiumButton(
                label: _isSaved ? 'Saved' : 'Save',
                icon: _isSaved
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                onPressed: _isSaved ? null : _saveToFavorites,
                isOutlined: true,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _heroNumber(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CountUpText(
          value: int.tryParse(value) ?? 0,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 40,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            height: 1.05,
            letterSpacing: -1,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: Colors.white.withValues(alpha: 0.75),
          ),
        ),
      ],
    );
  }

  String _formatNum(int value) => NumberFormat.decimalPattern().format(value);
}
