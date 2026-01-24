import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/models.dart';
import '../../../shared/widgets/widgets.dart';
import '../providers/product_provider.dart';
import '../../cart/providers/cart_provider.dart';
import '../../wishlist/providers/wishlist_provider.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadProducts(refresh: true);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<ProductProvider>().loadProducts();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.search),
            onPressed: () => Navigator.pushNamed(context, '/search'),
          ),
          IconButton(
            icon: const Icon(LucideIcons.slidersHorizontal),
            onPressed: _showFilterBottomSheet,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Chips
          _buildFilterChips(),

          // Products Grid
          Expanded(
            child: Consumer3<ProductProvider, CartProvider, WishlistProvider>(
              builder: (context, productProvider, cartProvider,
                  wishlistProvider, _) {
                if (productProvider.isLoading &&
                    productProvider.products.isEmpty) {
                  return const ProductGridShimmer();
                }

                if (productProvider.products.isEmpty) {
                  return EmptyStateWidget(
                    icon: LucideIcons.package,
                    title: 'No products found',
                    subtitle: 'Try adjusting your filters',
                    buttonText: 'Clear Filters',
                    onButtonPressed: () => productProvider.clearFilters(),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => productProvider.loadProducts(refresh: true),
                  child: GridView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.7,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: productProvider.products.length +
                        (productProvider.hasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index >= productProvider.products.length) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }

                      final product = productProvider.products[index];
                      return ProductCard(
                        product: product,
                        isInWishlist: wishlistProvider.isInWishlist(product.id),
                        onTap: () => Navigator.pushNamed(
                            context, '/product/${product.id}'),
                        onAddToCart: () {
                          cartProvider.addToCart(product);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${product.name} added to cart'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        onToggleWishlist: () =>
                            wishlistProvider.toggleWishlist(product),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    return Consumer<ProductProvider>(
      builder: (context, provider, _) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              // Category Filter
              _buildFilterChip(
                label: provider.selectedCategory?.name ?? 'All Categories',
                isSelected: provider.selectedCategory != null,
                onTap: _showCategoryPicker,
              ),
              const SizedBox(width: 8),

              // Sort Filter
              _buildFilterChip(
                label: _getSortLabel(provider.sortBy),
                isSelected: provider.sortBy != 'newest',
                onTap: _showSortPicker,
              ),
              const SizedBox(width: 8),

              // AR Filter
              FilterChip(
                label: const Text('AR Ready'),
                selected: false,
                onSelected: (selected) {
                  // Toggle AR filter
                },
                avatar: const Icon(LucideIcons.view, size: 16),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : AppTheme.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              LucideIcons.chevronDown,
              size: 16,
              color: isSelected ? Colors.white : AppTheme.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  String _getSortLabel(String sortBy) {
    switch (sortBy) {
      case 'price_asc':
        return 'Price: Low to High';
      case 'price_desc':
        return 'Price: High to Low';
      case 'rating':
        return 'Top Rated';
      case 'newest':
      default:
        return 'Newest';
    }
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => _FilterBottomSheet(
          scrollController: scrollController,
        ),
      ),
    );
  }

  void _showCategoryPicker() {
    final provider = context.read<ProductProvider>();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Category',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('All Categories'),
              leading: const Icon(LucideIcons.layoutGrid),
              selected: provider.selectedCategory == null,
              onTap: () {
                provider.setCategory(null);
                Navigator.pop(context);
              },
            ),
            ...ProductCategory.values.map((category) => ListTile(
                  title: Text(category.name.toUpperCase()),
                  leading: Icon(_getCategoryIcon(category)),
                  selected: provider.selectedCategory == category,
                  onTap: () {
                    provider.setCategory(category);
                    Navigator.pop(context);
                  },
                )),
          ],
        ),
      ),
    );
  }

  void _showSortPicker() {
    final provider = context.read<ProductProvider>();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Sort By',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...[
              {'value': 'newest', 'label': 'Newest First'},
              {'value': 'price_asc', 'label': 'Price: Low to High'},
              {'value': 'price_desc', 'label': 'Price: High to Low'},
              {'value': 'rating', 'label': 'Top Rated'},
            ].map((sort) => ListTile(
                  title: Text(sort['label']!),
                  selected: provider.sortBy == sort['value'],
                  trailing: provider.sortBy == sort['value']
                      ? const Icon(LucideIcons.check,
                          color: AppTheme.primaryColor)
                      : null,
                  onTap: () {
                    provider.setSortBy(sort['value']!);
                    Navigator.pop(context);
                  },
                )),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(ProductCategory category) {
    switch (category) {
      case ProductCategory.furniture:
        return LucideIcons.sofa;
      case ProductCategory.electronics:
        return LucideIcons.monitor;
      case ProductCategory.decor:
        return LucideIcons.palette;
      case ProductCategory.lighting:
        return LucideIcons.lamp;
      case ProductCategory.appliances:
        return LucideIcons.refrigerator;
      case ProductCategory.outdoor:
        return LucideIcons.trees;
    }
  }
}

class _FilterBottomSheet extends StatelessWidget {
  final ScrollController scrollController;

  const _FilterBottomSheet({required this.scrollController});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: ListView(
        controller: scrollController,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Filters',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () {
                  context.read<ProductProvider>().clearFilters();
                  Navigator.pop(context);
                },
                child: const Text('Clear All'),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Price Range
          const Text(
            'Price Range',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          RangeSlider(
            values: const RangeValues(0, 2000),
            min: 0,
            max: 5000,
            divisions: 50,
            labels: const RangeLabels('₹0', '₹2000'),
            onChanged: (values) {},
          ),
          const SizedBox(height: 24),

          // AR Support
          const Text(
            'AR Features',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              FilterChip(
                label: const Text('3D Models'),
                selected: false,
                onSelected: (selected) {},
              ),
              FilterChip(
                label: const Text('AR Preview'),
                selected: false,
                onSelected: (selected) {},
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Rating
          const Text(
            'Minimum Rating',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [4.5, 4.0, 3.5, 3.0]
                .map((rating) => FilterChip(
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(LucideIcons.star,
                              size: 14, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text('$rating+'),
                        ],
                      ),
                      selected: false,
                      onSelected: (selected) {},
                    ))
                .toList(),
          ),
          const SizedBox(height: 32),

          // Apply Button
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
            ),
            child: const Text('Apply Filters'),
          ),
        ],
      ),
    );
  }
}
