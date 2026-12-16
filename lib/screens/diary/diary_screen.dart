import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/diary_entry.dart';
import '../../providers/diary_provider.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_spacing.dart';
import '../../utils/app_text_styles.dart';
import '../../widgets/diary_entry_card.dart';
import 'add_diary_entry_screen.dart';

class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key});

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  final List<String> filterOptions = ['All entries', 'Last 7 days', 'Last 30 days'];
  String selectedFilter = 'All entries';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<DiaryProvider>().loadEntries();
    });
  }

  List<DiaryEntry> _filteredEntries(List<DiaryEntry> allEntries) {
    final now = DateTime.now();
    final result = allEntries.where((entry) {
      final daysAgo = now.difference(entry.date).inDays;
      if (selectedFilter == 'Last 7 days') {
        return daysAgo < 7;
      } else if (selectedFilter == 'Last 30 days') {
        return daysAgo < 30;
      }
      return true;
    }).toList();

    // newest first
    result.sort((a, b) => b.date.compareTo(a.date));
    return result;
  }

  Future<void> _openNewEntry() async {
    final result = await Navigator.pushNamed(context, '/add-diary-entry');
    if (!mounted) return;

    if (result is DiaryEntry) {
      final saved = await context.read<DiaryProvider>().addEntry(result);
      if (!saved) {
        _showMessage('Could not save entry. Please try again.');
      }
    }
  }

  Future<void> _openEditEntry(DiaryEntry entry) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddDiaryEntryScreen(entry: entry),
      ),
    );
    if (!mounted) return;

    if (result is DiaryEntry) {
      final updated = await context.read<DiaryProvider>().updateEntry(result);
      if (updated) {
        _showMessage('Entry updated');
      } else {
        _showMessage('Could not update entry. Please try again.');
      }
    }
  }

  Future<void> _deleteEntry(DiaryEntry entry) async {
    final deleted = await context.read<DiaryProvider>().deleteEntry(entry);
    if (deleted) {
      _showMessage('Entry deleted');
    } else {
      _showMessage('Could not delete entry. Please try again.');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _confirmDelete(DiaryEntry entry) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.white,
          title: const Text('Delete entry?', style: AppTextStyles.sectionTitle),
          content: const Text(
            'This diary entry will be removed.',
            style: AppTextStyles.body,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _deleteEntry(entry);
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.white,
          title: const Text('Filter by date', style: AppTextStyles.sectionTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: filterOptions.map((option) {
              return ListTile(
                title: Text(option, style: AppTextStyles.body),
                trailing: selectedFilter == option
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () {
                  setState(() {
                    selectedFilter = option;
                  });
                  Navigator.pop(dialogContext);
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildBody(DiaryProvider diary) {
    if (diary.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (diary.error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: AppColors.error, size: 40),
            const SizedBox(height: AppSpacing.sm),
            Text(
              diary.error!,
              style: AppTextStyles.bodyGray,
              textAlign: TextAlign.center,
            ),
            TextButton(
              onPressed: () => diary.loadEntries(),
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }

    final entries = _filteredEntries(diary.entries);

    if (entries.isEmpty) {
      return const Center(
        child: Text(
          'No entries yet.\nTap + to add how your skin feels today.',
          style: AppTextStyles.bodyGray,
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        return DiaryEntryCard(
          entry: entry,
          onEdit: () => _openEditEntry(entry),
          onDelete: () => _confirmDelete(entry),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final diary = context.watch<DiaryProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton(
        onPressed: _openNewEntry,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        shape: const CircleBorder(),
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text('Skin Diary', style: AppTextStyles.pageTitle),
                  ),
                  GestureDetector(
                    onTap: _showFilterDialog,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.lightSage,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.filter_alt_outlined, size: 16),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            selectedFilter == 'All entries' ? 'Filter' : selectedFilter,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.textDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: _buildBody(diary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
