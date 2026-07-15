import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:smartage/models/calculation_result.dart';
import 'package:smartage/repositories/calculation_repository.dart';
import 'package:smartage/theme/app_theme.dart';
import 'package:smartage/widgets/premium_widgets.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  List<CalculationResult> _history = [];
  List<CalculationResult> _filteredHistory = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final history = await CalculationRepository.getHistory();
    if (mounted) {
      setState(() {
        _history = history;
        _filteredHistory = _applyFilter(history, _searchQuery);
        _isLoading = false;
      });
    }
  }

  List<CalculationResult> _applyFilter(
      List<CalculationResult> source, String query) {
    if (query.isEmpty) return source;
    final q = query.toLowerCase();
    return source.where((item) {
      final name = item.name?.toLowerCase() ?? '';
      final dateStr =
          DateFormat('MMM d, yyyy').format(item.dateOfBirth).toLowerCase();
      return name.contains(q) || dateStr.contains(q);
    }).toList();
  }

  void _filterHistory(String query) {
    setState(() {
      _searchQuery = query;
      _filteredHistory = _applyFilter(_history, query);
    });
  }

  Future<void> _deleteItem(CalculationResult item) async {
    await CalculationRepository.deleteFromHistory(item.id);
    _loadHistory();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Removed from history')),
      );
    }
  }

  Future<void> _clearAll() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear all history?'),
        content: const Text(
            'All calculation records will be permanently deleted.'),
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
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await CalculationRepository.clearHistory();
      _loadHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          if (_history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: _clearAll,
              tooltip: 'Clear all',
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
              hint: 'Search by name or date…',
              prefixIcon: Icons.search_rounded,
              suffixIcon: _searchQuery.isNotEmpty ? Icons.close_rounded : null,
              onSuffixTap: () => _filterHistory(''),
              onChanged: _filterHistory,
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredHistory.isEmpty
                    ? PremiumEmptyState(
                        icon: Icons.history_rounded,
                        title: _searchQuery.isEmpty
                            ? 'No history yet'
                            : 'No matches found',
                        subtitle: _searchQuery.isEmpty
                            ? 'Every age you calculate will\nshow up here'
                            : 'Try a different search',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(
                          AppTheme.spacingMd,
                          AppTheme.spacingSm,
                          AppTheme.spacingMd,
                          AppTheme.spacingXxl,
                        ),
                        itemCount: _filteredHistory.length,
                        itemBuilder: (context, index) {
                          final item = _filteredHistory[index];
                          return _HistoryCard(
                            item: item,
                            onDelete: () => _deleteItem(item),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final CalculationResult item;
  final VoidCallback onDelete;

  const _HistoryCard({required this.item, required this.onDelete});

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
                      item.name?.isNotEmpty == true
                          ? item.name!
                          : 'Age calculation',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      DateFormat('MMM d, yyyy · HH:mm').format(item.createdAt),
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded, size: 20),
                color: theme.colorScheme.onSurfaceVariant,
                tooltip: 'Delete',
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              PremiumBadge(
                label: '${item.years}y ${item.months}m ${item.days}d',
                color: AppTheme.primaryColor,
                icon: Icons.timelapse_rounded,
              ),
              PremiumBadge(
                label: item.zodiacSign,
                color: AppTheme.warningColor,
                icon: Icons.star_rounded,
              ),
              PremiumBadge(
                label: DateFormat('MMM d, yyyy').format(item.dateOfBirth),
                color: AppTheme.secondaryColor,
                icon: Icons.cake_outlined,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
