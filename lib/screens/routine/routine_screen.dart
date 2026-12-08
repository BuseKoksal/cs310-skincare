
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/routine_provider.dart';
import '../../data/user_data.dart';
import '../../models/product.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_spacing.dart';
import '../../utils/app_text_styles.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/routine_product_card.dart';

class RoutineScreen extends StatefulWidget {
  final void Function()? onAddProduct;

  const RoutineScreen({super.key, this.onAddProduct});

  @override
  State<RoutineScreen> createState() => _RoutineScreenState();
}

class _RoutineScreenState extends State<RoutineScreen> {
  bool isMorning = true;

  // LOAD ROUTINES WHEN SCREEN OPENS
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<RoutineProvider>().loadRoutines();
      }
    });
  }

  // GREETING
  String _greeting() {
    final hour = DateTime.now().hour;

    if (hour < 12) {
      return 'Good morning';
    } else if (hour < 18) {
      return 'Good afternoon';
    }

    return 'Good evening';
  }

  // REMOVE PRODUCT FROM FIRESTORE
  Future<void> _removeProduct(Product product) async {
    final provider = context.read<RoutineProvider>();

    if (provider.isUpdating || provider.isLoading) return;

    final removed = await provider.removeProduct(
      product,
      isMorning,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          removed
              ? '${product.name} removed from your routine'
              : provider.error ?? 'Failed to remove product.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RoutineProvider>();

    final products = isMorning
        ? provider.morningProducts
        : provider.eveningProducts;

    return Scaffold(
      backgroundColor: AppColors.background,

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // GREETING
              Row(
                children: [
                  Text(
                    '${_greeting()}, ${UserData.name}!',
                    style: AppTextStyles.caption,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  const Icon(
                    Icons.wb_sunny_outlined,
                    size: 14,
                  ),
                ],
              ),

              // PAGE TITLE
              const Text(
                'My Routine',
                style: AppTextStyles.pageTitle,
              ),

              const SizedBox(height: AppSpacing.md),

              // MORNING AND EVENING TABS
              Row(
                children: [
                  Expanded(
                    child: _routineTab(
                      'Morning',
                      Icons.wb_sunny_outlined,
                      true,
                    ),
                  ),

                  const SizedBox(width: AppSpacing.md),

                  Expanded(
                    child: _routineTab(
                      'Evening',
                      Icons.nightlight_outlined,
                      false,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.md),

              // UPDATING STATE
              if (provider.isUpdating)
                const LinearProgressIndicator(
                  color: AppColors.primary,
                ),

              // ROUTINE PRODUCTS
              Expanded(
                child: provider.isLoading

                // LOADING STATE
                    ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                  ),
                )

                // ERROR STATE
                    : provider.error != null
                    ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: AppColors.primary,
                        size: 40,
                      ),

                      const SizedBox(
                        height: AppSpacing.md,
                      ),

                      Text(
                        provider.error!,
                        style: AppTextStyles.bodyGray,
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(
                        height: AppSpacing.sm,
                      ),

                      ElevatedButton(
                        onPressed: provider.isUpdating
                            ? null
                            : () {
                          context
                              .read<RoutineProvider>()
                              .loadRoutines();
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )

                // EMPTY STATE
                    : products.isEmpty
                    ? const Center(
                  child: Text(
                    'No products in this routine yet.',
                    style: AppTextStyles.bodyGray,
                    textAlign: TextAlign.center,
                  ),
                )

                // SUCCESS STATE
                    : ListView.builder(
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];

                    return RoutineProductCard(
                      product: product,
                      onRemove: () {
                        _removeProduct(product);
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: AppSpacing.sm),

              // ADD PRODUCT BUTTON
              PrimaryButton(
                label: 'Add Product',
                icon: Icons.add,
                onPressed: provider.isLoading ||
                    provider.isUpdating
                    ? null
                    : widget.onAddProduct,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // MORNING AND EVENING TAB DESIGN
  Widget _routineTab(
      String label,
      IconData icon,
      bool morning,
      ) {
    final selected = isMorning == morning;

    final color = selected
        ? AppColors.white
        : AppColors.textDark;

    return GestureDetector(
      onTap: () {
        if (context.read<RoutineProvider>().isUpdating) {
          return;
        }

        setState(() {
          isMorning = morning;
        });
      },

      child: Container(
        height: 40,

        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary
              : Colors.transparent,

          borderRadius: BorderRadius.circular(
            AppSpacing.radiusPill,
          ),
        ),

        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: color,
            ),

            const SizedBox(width: AppSpacing.xs),

            Text(
              label,
              style: AppTextStyles.button.copyWith(
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
