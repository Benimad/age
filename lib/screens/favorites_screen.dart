import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:smartage/models/calculation_result.dart';
import 'package:smartage/repositories/calculation_repository.dart';
import 'package:smartage/services/pdf_service.dart';
import 'package:smartage/theme/app_theme.dart';
import 'package:smartage/widgets/premium_widgets.dart';

class FavoritesScreen extends ConsumerStatefulWidget {
  const FavoritesScreen({super.key});

  @override
  ConsumerState<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends ConsumerState<FavoritesScreen> {
  List<CalculationResult> _favorites = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final favorites = await CalculationRepository.getFavorites();
    if (mounted) {
      setState(() {
        _favorites = favorites;
        _isLoading = false;
      });
    }
  }

  Future<void> _removeFavorite(CalculationResult item) async {
    await CalculationRepository.removeFromFavorites(item.id);
    _loadFavorites();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Removed from favorites'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              await CalculationRepository.addToFavorites(item);
              _loadFavorites();
            },
          ),
        ),
      );
    }
  }

  Future<void> _shareItem(CalculationResult item) async {
    await PdfService.shareResult(item);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _favorites.isEmpty
              ? const PremiumEmptyState(
                  icon: Icons.favorite_rounded,
                  title: 'No favorites yet',
                  subtitle:
                      'Save calculations you want to keep\nand find them here',
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.spacingMd,
                    AppTheme.spacingSm,
                    AppTheme.spacingMd,
                    AppTheme.spacingXxl,
                  ),
                  itemCount: _favorites.length,
                  itemBuilder: (context, index) {
                    final item = _favorites[index];
                    return _FavoriteCard(
                      item: item,
                      onRemove: () => _removeFavorite(item),
                      onShare: () => _shareItem(item),
                    );
                  },
                ),
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  final CalculationResult item;
  final VoidCallback onRemove;
  final VoidCallback onShare;

  const _FavoriteCard({
    required this.item,
    required this.onRemove,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PremiumCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PremiumAvatar(
                initials: item.name?.isNotEmpty == true ? item.name! : '?',
                size: 48,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name?.isNotEmpty == true ? item.name! : 'Unnamed',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Born ${DateFormat('MMM d, yyyy').format(item.dateOfBirth)}',
                      style: GoogleFonts.inter(
                        fontSize: 12.5,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onShare,
                icon: const Icon(Icons.ios_share_rounded, size: 20),
                color: theme.colorScheme.onSurfaceVariant,
                tooltip: 'Share',
              ),
              IconButton(
                onPressed: onRemove,
                icon: const Icon(Icons.favorite_rounded, size: 20),
                color: AppTheme.tertiaryColor,
                tooltip: 'Remove from favorites',
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest
                  .withValues(alpha: theme.brightness == Brightness.light ? 0.6 : 1),
              borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
            ),
            child: Row(
              children: [
                _ageBlock(theme, '${item.years}', 'YEARS',
                    AppTheme.primaryColor),
                _divider(theme),
                _ageBlock(theme, '${item.months}', 'MONTHS',
                    AppTheme.secondaryColor),
                _divider(theme),
                _ageBlock(
                    theme, '${item.days}', 'DAYS', AppTheme.tertiaryColor),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider(ThemeData theme) => Container(
        width: 1,
        height: 32,
        color: theme.colorScheme.outline,
      );

  Widget _ageBlock(ThemeData theme, String value, String label, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
