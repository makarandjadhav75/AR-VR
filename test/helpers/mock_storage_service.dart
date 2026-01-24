import 'package:ar_vr/data/models/models.dart';
import 'package:ar_vr/data/services/storage_service.dart';

class MockStorageService extends StorageService {
  List<CartItem> _cartItems = [];
  List<String> _wishlistIds = [];
  List<String> _recentlyViewedIds = [];
  List<ARSnapshot> _arSnapshots = [];
  UserPreferences _userPreferences = const UserPreferences();

  @override
  Future<void> init() async {}

  @override
  Future<List<CartItem>> getCartItems() async => _cartItems;

  @override
  Future<void> saveCartItems(List<CartItem> items) async {
    _cartItems = List.from(items);
  }

  @override
  Future<void> clearCart() async {
    _cartItems = [];
  }

  @override
  Future<List<String>> getWishlistIds() async => _wishlistIds;

  @override
  Future<void> saveWishlistIds(List<String> ids) async {
    _wishlistIds = List.from(ids);
  }

  @override
  Future<void> addToWishlist(String productId) async {
    if (!_wishlistIds.contains(productId)) {
      _wishlistIds.add(productId);
    }
  }

  @override
  Future<void> removeFromWishlist(String productId) async {
    _wishlistIds.remove(productId);
  }

  @override
  Future<bool> isInWishlist(String productId) async {
    return _wishlistIds.contains(productId);
  }

  @override
  Future<List<String>> getRecentlyViewedIds() async => _recentlyViewedIds;

  @override
  Future<void> addToRecentlyViewed(String productId) async {
    _recentlyViewedIds.remove(productId);
    _recentlyViewedIds.insert(0, productId);
    if (_recentlyViewedIds.length > 20) _recentlyViewedIds.removeLast();
  }

  @override
  Future<List<ARSnapshot>> getARSnapshots() async => _arSnapshots;

  @override
  Future<void> saveARSnapshot(ARSnapshot snapshot) async {
    _arSnapshots.insert(0, snapshot);
    if (_arSnapshots.length > 50) _arSnapshots.removeLast();
  }

  @override
  Future<void> deleteARSnapshot(String id) async {
    _arSnapshots.removeWhere((s) => s.id == id);
  }

  @override
  Future<UserPreferences> getUserPreferences() async => _userPreferences;

  @override
  Future<void> saveUserPreferences(UserPreferences preferences) async {
    _userPreferences = preferences;
  }

  @override
  Future<void> clear() async {
    _cartItems = [];
    _wishlistIds = [];
    _recentlyViewedIds = [];
    _arSnapshots = [];
    _userPreferences = const UserPreferences();
  }
}
