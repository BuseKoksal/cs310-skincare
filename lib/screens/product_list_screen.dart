
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/product_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_spacing.dart';
import '../utils/app_text_styles.dart';
import 'product_detail_screen.dart';

class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final filteredProducts = productProvider.filteredProducts;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Products',
          style: AppTextStyles.subtitle,
        ),
        backgroundColor: AppColors.background,
      ),
      body: Column(
        children: [
          // SEARCH BAR
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: TextFormField(
              initialValue: productProvider.searchQuery,
              style: AppTextStyles.body,
              decoration: InputDecoration(
                hintText: 'Search products...',
                hintStyle: AppTextStyles.bodyGray,
                prefixIcon: const Icon(
                  Icons.search,
                  color: AppColors.primary,
                ),
                filled: true,
                fillColor: AppColors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    AppSpacing.radius,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    AppSpacing.radius,
                  ),
                  borderSide: const BorderSide(
                    color: AppColors.border,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    AppSpacing.radius,
                  ),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 2,
                  ),
                ),
              ),
              onChanged: (value) {
                context
                    .read<ProductProvider>()
                    .setSearchQuery(value);
              },
            ),
          ),

          // CATEGORY FILTERS
          SizedBox(
            height: 55,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
              ),
              children: productProvider.categories.map((category) {
                return Padding(
                  padding: const EdgeInsets.only(
                    right: AppSpacing.sm,
                  ),
                  child: ChoiceChip(
                    label: Text(category),
                    selected:
                    productProvider.selectedCategory == category,
                    selectedColor: AppColors.sageSelected,
                    backgroundColor: AppColors.white,
                    onSelected: (_) {
                      context
                          .read<ProductProvider>()
                          .setCategory(category);
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          // PRODUCT CARDS
          Expanded(
            child: productProvider.isLoading
                ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            )

            // ERROR STATE
                : productProvider.error != null
                ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: AppColors.primary,
                    size: 40,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    productProvider.error!,
                    style: AppTextStyles.bodyGray,
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      context
                          .read<ProductProvider>()
                          .loadProducts();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )

            // EMPTY STATE
                : filteredProducts.isEmpty
                ? const Center(
              child: Text(
                'No products found.',
                style: AppTextStyles.bodyGray,
              ),
            )

            // SUCCESS STATE
                : ListView.builder(
              itemCount: filteredProducts.length,
              itemBuilder: (context, index) {
                final product = filteredProducts[index];

                return Card(
                  color: AppColors.white,
                  margin: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusLarge,
                    ),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(
                      AppSpacing.sm,
                    ),

                    // OPEN PRODUCT DETAIL
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ProductDetailScreen(
                                product: product,
                              ),
                        ),
                      );
                    },

                    // NETWORK IMAGE
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusSmall,
                      ),
                      child: Image.network(
                        product.imageUrl,
                        width: 55,
                        height: 55,
                        fit: BoxFit.cover,
                        errorBuilder:
                            (context, error, stackTrace) {
                          return const SizedBox(
                            width: 55,
                            height: 55,
                            child: Icon(
                              Icons.spa,
                              color: AppColors.primary,
                              size: 35,
                            ),
                          );
                        },
                      ),
                    ),

                    title: Text(
                      product.name,
                      style: AppTextStyles.cardTitle,
                    ),

                    subtitle: Text(
                      '${product.brand} • ${product.category}',
                      style: AppTextStyles.bodyGray,
                    ),

                    trailing: const Icon(
                      Icons.chevron_right,
                      color: AppColors.primary,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
