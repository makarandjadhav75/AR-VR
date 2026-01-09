import 'package:flutter/foundation.dart';
import '../../../data/models/models.dart';
import '../../../data/services/services.dart';

class WishlistProvider extends ChangeNotifier {
  final StorageService _storageService;
  final MockDataService _dataService = MockDataService();

  List<String> _wishlistIds = [];
  List<Product> _wishlistProducts = [];
  bool _isLoading = false;

  WishlistProvider(this._storageService);

  List<Product> get products => _wishlistProducts;
  List<String> get productIds => _wishlistIds;
  bool get isLoading => _isLoading;
  bool get isEmpty => _wishlistIds.isEmpty;
  int get itemCount => _wishlistIds.length;

  Future<void> loadWishlist() async {
    _isLoading = true;
    notifyListeners();

    _wishlistIds = await _storageService.getWishlistIds();
    _wishlistProducts = _wishlistIds
        .map((id) => _dataService.getProductById(id))
        .whereType<Product>()
        .toList();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> toggleWishlist(Product product) async {
    if (isInWishlist(product.id)) {
      await removeFromWishlist(product.id);
    } else {
      await addToWishlist(product);
    }
  }

  Future<void> addToWishlist(Product product) async {
    if (!_wishlistIds.contains(product.id)) {
      _wishlistIds.add(product.id);
      _wishlistProducts.add(product);
      await _storageService.addToWishlist(product.id);
      notifyListeners();
    }
  }

  Future<void> removeFromWishlist(String productId) async {
    _wishlistIds.remove(productId);
    _wishlistProducts.removeWhere((p) => p.id == productId);
    await _storageService.removeFromWishlist(productId);
    notifyListeners();
  }

  bool isInWishlist(String productId) {
    return _wishlistIds.contains(productId);
  }

  Future<void> clearWishlist() async {
    _wishlistIds = [];
    _wishlistProducts = [];
    await _storageService.saveWishlistIds([]);
    notifyListeners();
  }
}
