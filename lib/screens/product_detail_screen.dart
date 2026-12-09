
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/routine_provider.dart';
import '../models/product.dart';
import '../utils/app_colors.dart';
import '../utils/app_spacing.dart';
import '../utils/app_text_styles.dart';
import '../widgets/primary_button.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;

  const ProductDetailScreen({
    super.key,
    required this.product,
  });

  // ADD PRODUCT TO FIRESTORE ROUTINE
  Future<void> _addToRoutine(BuildContext context) async {
    final bool? isMorning = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Add to Routine'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Choose which routine to add this product to.',
              ),

              const SizedBox(height: 16),

              // MORNING ROUTINE
              ListTile(
                leading: const Icon(
                  Icons.wb_sunny_outlined,
                  color: AppColors.primary,
                ),
                title: const Text('Morning Routine'),
                onTap: () {
                  Navigator.pop(dialogContext, true);
                },
              ),

              // EVENING ROUTINE
              ListTile(
                leading: const Icon(
                  Icons.nightlight_outlined,
                  color: AppColors.primary,
                ),
                title: const Text('Evening Routine'),
                onTap: () {
                  Navigator.pop(dialogContext, false);
                },
              ),
            ],
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );

    if (isMorning == null || !context.mounted) return;

    final provider = context.read<RoutineProvider>();

    if (provider.isUpdating || provider.isLoading) return;

    final added = await provider.addProduct(
      product,
      isMorning,
    );

    if (!context.mounted) return;

    final routineName = isMorning ? 'morning' : 'evening';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added
              ? '${product.name} added to your $routineName routine!'
              : provider.error ?? 'Failed to add product.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text(
          'Product Details',
          style: AppTextStyles.subtitle,
        ),
        backgroundColor: AppColors.background,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // PRODUCT NETWORK IMAGE
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(
                    AppSpacing.radiusLarge,
                  ),
                  child: Image.network(
                    product.imageUrl,
                    height: 200,
                    width: 200,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 200,
                        width: 200,
                        color: AppColors.lightSage,
                        child: const Icon(
                          Icons.spa,
                          size: 100,
                          color: AppColors.primary,
                        ),
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              // PRODUCT NAME
              Text(
                product.name,
                style: AppTextStyles.pageTitle.copyWith(
                  color: AppColors.primaryDark,
                ),
              ),

              const SizedBox(height: AppSpacing.sm),

              // BRAND
              Text(
                product.brand,
                style: AppTextStyles.subtitle.copyWith(
                  color: AppColors.textGray,
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // CATEGORY
              const Text(
                'Category',
                style: AppTextStyles.sectionTitle,
              ),

              const SizedBox(height: AppSpacing.sm),

              Text(
                product.category,
                style: AppTextStyles.body,
              ),

              const SizedBox(height: AppSpacing.lg),

              // RECOMMENDED SKIN TYPE
              const Text(
                'Recommended Skin Type',
                style: AppTextStyles.sectionTitle,
              ),

              const SizedBox(height: AppSpacing.sm),

              Text(
                product.skinType,
                style: AppTextStyles.body,
              ),

              const SizedBox(height: AppSpacing.lg),

              // DESCRIPTION
              const Text(
                'Description',
                style: AppTextStyles.sectionTitle,
              ),

              const SizedBox(height: AppSpacing.sm),

              Text(
                product.description,
                style: AppTextStyles.body,
              ),

              const SizedBox(height: AppSpacing.xl),

              // ADD TO ROUTINE BUTTON
              Consumer<RoutineProvider>(
                builder: (context, provider, child) {
                  return Column(
                    children: [
                      PrimaryButton(
                        label: provider.isUpdating
                            ? 'Adding...'
                            : 'Add to Routine',
                        icon: Icons.add,
                        onPressed: provider.isUpdating ||
                            provider.isLoading
                            ? null
                            : () => _addToRoutine(context),
                      ),

                      if (provider.isUpdating) ...[
                        const SizedBox(height: AppSpacing.md),

                        const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
