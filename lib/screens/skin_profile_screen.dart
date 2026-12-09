
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/skin_profile_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_text_styles.dart';
import '../utils/app_spacing.dart';
import '../widgets/primary_button.dart';

class SkinProfileScreen extends StatefulWidget {
  const SkinProfileScreen({super.key});

  @override
  State<SkinProfileScreen> createState() =>
      _SkinProfileScreenState();
}

class _SkinProfileScreenState extends State<SkinProfileScreen> {
  String? selectedSkinType;

  final Set<String> selectedConcerns = {};

  final List<String> skinTypes = [
    'Dry',
    'Oily',
    'Combination',
    'Normal',
  ];

  final List<String> skinConcerns = [
    'Acne',
    'Dryness',
    'Redness',
    'Sensitivity',
    'Dark Spots',
  ];

  // Load saved profile when the screen opens
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadProfile();
      }
    });
  }

  Future<void> _loadProfile() async {
    final provider = context.read<SkinProfileProvider>();

    await provider.loadProfile();

    if (!mounted) return;

    final profile = provider.profile;

    setState(() {
      selectedSkinType = profile?.skinType;
      selectedConcerns.clear();

      if (profile != null) {
        selectedConcerns.addAll(profile.concerns);
      }
    });
  }

  // Save profile to Firestore
  Future<void> _saveProfile() async {
    if (selectedSkinType == null) return;

    final provider = context.read<SkinProfileProvider>();

    final success = await provider.saveProfile(
      selectedSkinType!,
      selectedConcerns.toList(),
    );

    if (!mounted) return;

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.error ?? 'Failed to save profile.',
          ),
        ),
      );

      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Profile Saved!'),
          content: Text(
            'Skin Type: $selectedSkinType\n'
                'Concerns: ${selectedConcerns.isEmpty ? "None" : selectedConcerns.join(", ")}',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);

                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/main',
                      (route) => false,
                );
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SkinProfileProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text('Skin Profile'),
        backgroundColor: AppColors.background,
      ),

      body: provider.isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
        ),
      )
          : SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // LOCAL SKINCARE IMAGE
              Center(
                child: Image.asset(
                  'assets/images/skincare.jpg',
                  height: 120,
                  fit: BoxFit.contain,
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // PAGE TITLE
              Text(
                'Your Skin Profile',
                style: AppTextStyles.pageTitle.copyWith(
                  color: AppColors.primaryDark,
                ),
              ),

              const SizedBox(height: AppSpacing.sm),

              // DESCRIPTION
              const Text(
                'Tell us about your skin to personalize your routine.',
                style: AppTextStyles.bodyGray,
              ),

              // ERROR STATE
              if (provider.error != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  provider.error!,
                  style: const TextStyle(
                    color: Colors.red,
                  ),
                ),
                TextButton(
                  onPressed: provider.isSaving
                      ? null
                      : _loadProfile,
                  child: const Text('Retry'),
                ),
              ],

              const SizedBox(height: AppSpacing.xl),

              // SKIN TYPE TITLE
              Text(
                'What is your skin type?',
                style: AppTextStyles.subtitle.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: AppSpacing.md),

              // SKIN TYPE CHOICES
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,

                children: skinTypes.map((type) {
                  return ChoiceChip(
                    label: Text(type),
                    selected: selectedSkinType == type,
                    selectedColor: AppColors.sageSelected,

                    onSelected: provider.isSaving
                        ? null
                        : (selected) {
                      setState(() {
                        selectedSkinType =
                        selected ? type : null;
                      });
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: AppSpacing.xl),

              // SKIN CONCERNS TITLE
              Text(
                'What are your skin concerns?',
                style: AppTextStyles.subtitle.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: AppSpacing.md),

              // SKIN CONCERNS CHOICES
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,

                children: skinConcerns.map((concern) {
                  return FilterChip(
                    label: Text(concern),
                    selected:
                    selectedConcerns.contains(concern),
                    selectedColor: AppColors.sageSelected,

                    onSelected: provider.isSaving
                        ? null
                        : (selected) {
                      setState(() {
                        if (selected) {
                          selectedConcerns.add(concern);
                        } else {
                          selectedConcerns.remove(concern);
                        }
                      });
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: AppSpacing.xl),

              // SAVE PROFILE BUTTON
              PrimaryButton(
                label: provider.isSaving
                    ? 'Saving...'
                    : 'Save Profile',

                onPressed: selectedSkinType == null ||
                    provider.isSaving
                    ? null
                    : _saveProfile,
              ),

              if (provider.isSaving) ...[
                const SizedBox(height: AppSpacing.md),
                const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
