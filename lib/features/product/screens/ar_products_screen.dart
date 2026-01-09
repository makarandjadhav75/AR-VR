import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/widgets.dart';
import '../providers/product_provider.dart';
import '../../cart/providers/cart_provider.dart';
import '../../wishlist/providers/wishlist_provider.dart';

class ARProductsScreen extends StatefulWidget {
  const ARProductsScreen({super.key});

  @override
  State<ARProductsScreen> createState() => _ARProductsScreenState();
}

class _ARProductsScreenState extends State<ARProductsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadARProducts();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AR Products'),
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.glasses),
            onPressed: () => Navigator.pushNamed(context, '/vr-showroom'),
            tooltip: 'VR Showroom',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'All AR'),
            Tab(text: '3D Models'),
            Tab(text: '2D AR'),
          ],
          labelColor: AppTheme.primaryColor,
          unselectedLabelColor: AppTheme.textSecondary,
          indicatorColor: AppTheme.primaryColor,
        ),
      ),
      body: Column(
        children: [
          // Info Banner
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryColor.withOpacity(0.1),
                  AppTheme.accentColor.withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.primaryColor.withOpacity(0.2),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    LucideIcons.view,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Preview in Your Space',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Tap any product to see it in AR',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        LucideIcons.box,
                        size: 14,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 4),
                      Consumer<ProductProvider>(
                        builder: (context, provider, _) => Text(
                          '${provider.arProducts.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Products Grid
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildProductGrid(filter: null),
                _buildProductGrid(filter: 'model3D'),
                _buildProductGrid(filter: 'image2D'),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/vr-showroom'),
        icon: const Icon(LucideIcons.glasses),
        label: const Text('VR Showroom'),
        backgroundColor: AppTheme.secondaryColor,
      ),
    );
  }

  Widget _buildProductGrid({String? filter}) {
    return Consumer3<ProductProvider, CartProvider, WishlistProvider>(
      builder: (context, productProvider, cartProvider, wishlistProvider, _) {
        var products = productProvider.arProducts;

        if (filter == 'model3D') {
          products = products.where((p) => p.has3DModel).toList();
        } else if (filter == 'image2D') {
          products = products.where((p) => !p.has3DModel).toList();
        }

        if (products.isEmpty) {
          return EmptyStateWidget(
            icon: LucideIcons.box,
            title: 'No AR products found',
            subtitle: filter != null
                ? 'No products with ${filter == 'model3D' ? '3D models' : '2D AR'} available'
                : 'Check back later for AR-enabled products',
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.7,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            return Stack(
              children: [
                ProductCard(
                  product: product,
                  isInWishlist: wishlistProvider.isInWishlist(product.id),
                  onTap: () => Navigator.pushNamed(
                    context,
                    '/ar-viewer/${product.id}',
                  ),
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
                ),
                // AR Quick Launch Button
                Positioned(
                  bottom: 70,
                  right: 8,
                  child: GestureDetector(
                    onTap: () => Navigator.pushNamed(
                      context,
                      '/ar-viewer/${product.id}',
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primaryColor.withOpacity(0.4),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        LucideIcons.view,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
