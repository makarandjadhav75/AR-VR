import 'package:flutter/material.dart';
import '../features/product/screens/home_screen.dart';
import '../features/product/screens/catalog_screen.dart';
import '../features/product/screens/product_detail_screen.dart';
import '../features/product/screens/search_screen.dart';
import '../features/product/screens/ar_products_screen.dart';
import '../features/ar_viewer/screens/ar_viewer_screen.dart';
import '../features/cart/screens/cart_screen.dart';
import '../features/wishlist/screens/wishlist_screen.dart';
import '../features/vr_showroom/screens/vr_showroom_screen.dart';
import 'main_navigation.dart';

class AppRoutes {
  static const String main = '/';
  static const String home = '/home';
  static const String catalog = '/catalog';
  static const String search = '/search';
  static const String arProducts = '/ar-products';
  static const String productDetail = '/product';
  static const String arViewer = '/ar-viewer';
  static const String cart = '/cart';
  static const String wishlist = '/wishlist';
  static const String vrShowroom = '/vr-showroom';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case main:
        return MaterialPageRoute(
          builder: (_) => const MainNavigation(),
        );

      case home:
        return MaterialPageRoute(
          builder: (_) => const HomeScreen(),
        );

      case catalog:
        return MaterialPageRoute(
          builder: (_) => const CatalogScreen(),
        );

      case search:
        return MaterialPageRoute(
          builder: (_) => const SearchScreen(),
        );

      case arProducts:
        return MaterialPageRoute(
          builder: (_) => const ARProductsScreen(),
        );

      case cart:
        return MaterialPageRoute(
          builder: (_) => const CartScreen(),
        );

      case wishlist:
        return MaterialPageRoute(
          builder: (_) => const WishlistScreen(),
        );

      case vrShowroom:
        return MaterialPageRoute(
          builder: (_) => const VRShowroomScreen(),
        );

      default:
        // Handle dynamic routes
        if (settings.name?.startsWith('/product/') ?? false) {
          final productId = settings.name!.split('/').last;
          return MaterialPageRoute(
            builder: (_) => ProductDetailScreen(productId: productId),
          );
        }

        if (settings.name?.startsWith('/ar-viewer/') ?? false) {
          final productId = settings.name!.split('/').last;
          return MaterialPageRoute(
            builder: (_) => ARViewerScreen(productId: productId),
          );
        }

        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('Route not found: ${settings.name}'),
            ),
          ),
        );
    }
  }
}
