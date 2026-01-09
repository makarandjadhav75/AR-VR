import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../../core/constants/app_constants.dart';

class StorageService {
  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Cart Operations
  Future<List<CartItem>> getCartItems() async {
    final jsonString = _prefs.getString(StorageKeys.cartItems);
    if (jsonString == null) return [];

    final List<dynamic> jsonList = json.decode(jsonString);
    return jsonList.map((e) => CartItem.fromJson(e)).toList();
  }

  Future<void> saveCartItems(List<CartItem> items) async {
    final jsonString = json.encode(items.map((e) => e.toJson()).toList());
    await _prefs.setString(StorageKeys.cartItems, jsonString);
  }

  Future<void> clearCart() async {
    await _prefs.remove(StorageKeys.cartItems);
  }

  // Wishlist Operations
  Future<List<String>> getWishlistIds() async {
    return _prefs.getStringList(StorageKeys.wishlistItems) ?? [];
  }

  Future<void> saveWishlistIds(List<String> ids) async {
    await _prefs.setStringList(StorageKeys.wishlistItems, ids);
  }

  Future<void> addToWishlist(String productId) async {
    final ids = await getWishlistIds();
    if (!ids.contains(productId)) {
      ids.add(productId);
      await saveWishlistIds(ids);
    }
  }

  Future<void> removeFromWishlist(String productId) async {
    final ids = await getWishlistIds();
    ids.remove(productId);
    await saveWishlistIds(ids);
  }

  Future<bool> isInWishlist(String productId) async {
    final ids = await getWishlistIds();
    return ids.contains(productId);
  }

  // Recently Viewed
  Future<List<String>> getRecentlyViewedIds() async {
    return _prefs.getStringList(StorageKeys.recentlyViewed) ?? [];
  }

  Future<void> addToRecentlyViewed(String productId) async {
    final ids = await getRecentlyViewedIds();
    ids.remove(productId);
    ids.insert(0, productId);
    if (ids.length > 20) ids.removeLast();
    await _prefs.setStringList(StorageKeys.recentlyViewed, ids);
  }

  // AR Snapshots
  Future<List<ARSnapshot>> getARSnapshots() async {
    final jsonString = _prefs.getString(StorageKeys.arSnapshots);
    if (jsonString == null) return [];

    final List<dynamic> jsonList = json.decode(jsonString);
    return jsonList.map((e) => ARSnapshot.fromJson(e)).toList();
  }

  Future<void> saveARSnapshot(ARSnapshot snapshot) async {
    final snapshots = await getARSnapshots();
    snapshots.insert(0, snapshot);
    if (snapshots.length > 50) snapshots.removeLast();

    final jsonString = json.encode(snapshots.map((e) => e.toJson()).toList());
    await _prefs.setString(StorageKeys.arSnapshots, jsonString);
  }

  Future<void> deleteARSnapshot(String id) async {
    final snapshots = await getARSnapshots();
    snapshots.removeWhere((s) => s.id == id);

    final jsonString = json.encode(snapshots.map((e) => e.toJson()).toList());
    await _prefs.setString(StorageKeys.arSnapshots, jsonString);
  }

  // User Preferences
  Future<UserPreferences> getUserPreferences() async {
    final jsonString = _prefs.getString(StorageKeys.userPreferences);
    if (jsonString == null) return const UserPreferences();

    return UserPreferences.fromJson(json.decode(jsonString));
  }

  Future<void> saveUserPreferences(UserPreferences preferences) async {
    final jsonString = json.encode(preferences.toJson());
    await _prefs.setString(StorageKeys.userPreferences, jsonString);
  }

  // Generic methods
  Future<void> clear() async {
    await _prefs.clear();
  }
}
