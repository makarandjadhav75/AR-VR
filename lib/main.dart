import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/theme/app_theme.dart';
import 'config/routes.dart';
import 'data/services/services.dart';
import 'features/product/providers/product_provider.dart';
import 'features/cart/providers/cart_provider.dart';
import 'features/wishlist/providers/wishlist_provider.dart';
import 'features/ar_viewer/providers/ar_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive for local storage
  await Hive.initFlutter();
  
  // Initialize storage service
  final storageService = StorageService();
  await storageService.init();
  
  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  
  runApp(ARShopApp(storageService: storageService));
}

class ARShopApp extends StatelessWidget {
  final StorageService storageService;
  
  const ARShopApp({super.key, required this.storageService});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider(storageService)),
        ChangeNotifierProvider(create: (_) => WishlistProvider(storageService)),
        ChangeNotifierProvider(create: (_) => ARProvider(storageService)),
      ],
      child: const _AppContent(),
    );
  }
}

class _AppContent extends StatefulWidget {
  const _AppContent();

  @override
  State<_AppContent> createState() => _AppContentState();
}

class _AppContentState extends State<_AppContent> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // Load initial data
    final cartProvider = context.read<CartProvider>();
    final wishlistProvider = context.read<WishlistProvider>();
    final arProvider = context.read<ARProvider>();
    
    await Future.wait([
      cartProvider.loadCart(),
      wishlistProvider.loadWishlist(),
      arProvider.loadSnapshots(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AR Shop',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      initialRoute: AppRoutes.main,
      onGenerateRoute: AppRoutes.generateRoute,
    );
  }
}

//
//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:provider/provider.dart';
// import 'package:hive_flutter/hive_flutter.dart';
// import 'core/theme/app_theme.dart';
// import 'config/routes.dart';
// import 'data/services/services.dart';
// import 'features/product/providers/product_provider.dart';
// import 'features/cart/providers/cart_provider.dart';
// import 'features/wishlist/providers/wishlist_provider.dart';
// import 'features/ar_viewer/providers/ar_provider.dart';
//
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//
//   // Initialize Hive for local storage
//   await Hive.initFlutter();
//
//   // Initialize storage service
//   final storageService = StorageService();
//   await storageService.init();
//
//   // Set preferred orientations
//   await SystemChrome.setPreferredOrientations([
//     DeviceOrientation.portraitUp,
//     DeviceOrientation.portraitDown,
//   ]);
//
//   // Set system UI overlay style
//   SystemChrome.setSystemUIOverlayStyle(
//     const SystemUiOverlayStyle(
//       statusBarColor: Colors.transparent,
//       statusBarIconBrightness: Brightness.dark,
//       systemNavigationBarColor: Colors.white,
//       systemNavigationBarIconBrightness: Brightness.dark,
//     ),
//   );
//
//   runApp(ARShopApp(storageService: storageService));
// }
//
// class ARShopApp extends StatelessWidget {
//   final StorageService storageService;
//
//   const ARShopApp({super.key, required this.storageService});
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiProvider(
//       providers: [
//         ChangeNotifierProvider(create: (_) => ProductProvider()),
//         ChangeNotifierProvider(create: (_) => CartProvider(storageService)),
//         ChangeNotifierProvider(create: (_) => WishlistProvider(storageService)),
//         ChangeNotifierProvider(create: (_) => ARProvider(storageService)),
//       ],
//       child: const _AppContent(),
//     );
//   }
// }
//
// class _AppContent extends StatefulWidget {
//   const _AppContent();
//
//   @override
//   State<_AppContent> createState() => _AppContentState();
// }
//
// class _AppContentState extends State<_AppContent> {
//   @override
//   void initState() {
//     super.initState();
//     _initializeApp();
//   }
//
//   Future<void> _initializeApp() async {
//     // Load initial data
//     final cartProvider = context.read<CartProvider>();
//     final wishlistProvider = context.read<WishlistProvider>();
//     final arProvider = context.read<ARProvider>();
//
//     await Future.wait([
//       cartProvider.loadCart(),
//       wishlistProvider.loadWishlist(),
//       arProvider.loadSnapshots(),
//     ]);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'AR Shop',
//       debugShowCheckedModeBanner: false,
//       theme: AppTheme.lightTheme,
//       darkTheme: AppTheme.darkTheme,
//       themeMode: ThemeMode.light,
//       initialRoute: AppRoutes.main,
//       onGenerateRoute: AppRoutes.generateRoute,
//     );
//   }
// }

