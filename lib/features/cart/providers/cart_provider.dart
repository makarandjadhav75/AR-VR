import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../../data/models/models.dart';
import '../../../data/services/services.dart';

class CartProvider extends ChangeNotifier {
  final StorageService _storageService;
  final _uuid = const Uuid();

  List<CartItem> _items = [];
  bool _isLoading = false;

  CartProvider(this._storageService);

  List<CartItem> get items => _items;
  bool get isLoading => _isLoading;
  bool get isEmpty => _items.isEmpty;
  int get itemCount => _items.length;

  int get totalQuantity => _items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal => _items.fold(0, (sum, item) => sum + item.totalPrice);

  double get tax => subtotal * 0.08; // 8% tax

  double get total => subtotal + tax;

  Future<void> loadCart() async {
    _isLoading = true;
    notifyListeners();

    _items = await _storageService.getCartItems();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addToCart(Product product, {int quantity = 1}) async {
    final existingIndex =
        _items.indexWhere((item) => item.product.id == product.id);

    if (existingIndex >= 0) {
      final existingItem = _items[existingIndex];
      _items[existingIndex] = existingItem.copyWith(
        quantity: existingItem.quantity + quantity,
      );
    } else {
      _items.add(CartItem(
        id: _uuid.v4(),
        product: product,
        quantity: quantity,
        addedAt: DateTime.now(),
      ));
    }

    await _saveCart();
    notifyListeners();
  }

  Future<void> removeFromCart(String itemId) async {
    _items.removeWhere((item) => item.id == itemId);
    await _saveCart();
    notifyListeners();
  }

  Future<void> updateQuantity(String itemId, int quantity) async {
    if (quantity <= 0) {
      await removeFromCart(itemId);
      return;
    }

    final index = _items.indexWhere((item) => item.id == itemId);
    if (index >= 0) {
      _items[index] = _items[index].copyWith(quantity: quantity);
      await _saveCart();
      notifyListeners();
    }
  }

  Future<void> incrementQuantity(String itemId) async {
    final index = _items.indexWhere((item) => item.id == itemId);
    if (index >= 0) {
      await updateQuantity(itemId, _items[index].quantity + 1);
    }
  }

  Future<void> decrementQuantity(String itemId) async {
    final index = _items.indexWhere((item) => item.id == itemId);
    if (index >= 0) {
      await updateQuantity(itemId, _items[index].quantity - 1);
    }
  }

  Future<void> clearCart() async {
    _items = [];
    await _storageService.clearCart();
    notifyListeners();
  }

  bool isInCart(String productId) {
    return _items.any((item) => item.product.id == productId);
  }

  int getQuantityInCart(String productId) {
    final item =
        _items.where((item) => item.product.id == productId).firstOrNull;
    return item?.quantity ?? 0;
  }

  Future<void> _saveCart() async {
    await _storageService.saveCartItems(_items);
  }
}
