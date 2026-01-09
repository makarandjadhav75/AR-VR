class AppConstants {
  AppConstants._();

  static const String appName = 'AR Shop';
  static const String appVersion = '1.0.0';

  // API Configuration
  static const String baseUrl = 'https://api.arshop.example.com/v1';
  static const int connectionTimeout = 30000;
  static const int receiveTimeout = 30000;

  // AR Configuration
  static const double defaultModelScale = 1.0;
  static const double minModelScale = 0.1;
  static const double maxModelScale = 3.0;
  static const double planeDetectionDistance = 3.0;

  // Cache Configuration
  static const int maxCacheAge = 7; // days
  static const int maxCacheSize = 100; // MB

  // Pagination
  static const int defaultPageSize = 20;

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 350);
  static const Duration longAnimation = Duration(milliseconds: 500);
}

class AssetPaths {
  AssetPaths._();

  static const String images = 'assets/images';
  static const String models = 'assets/models';
  static const String icons = 'assets/icons';
}

class StorageKeys {
  StorageKeys._();

  static const String cartItems = 'cart_items';
  static const String wishlistItems = 'wishlist_items';
  static const String userPreferences = 'user_preferences';
  static const String recentlyViewed = 'recently_viewed';
  static const String arSnapshots = 'ar_snapshots';
}
