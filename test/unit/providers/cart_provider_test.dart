import 'package:flutter_test/flutter_test.dart';
import 'package:ar_vr/data/models/product_model.dart';
import 'package:ar_vr/features/cart/providers/cart_provider.dart';
import '../../helpers/mock_storage_service.dart';

void main() {
  group('CartProvider Tests', () {
    late CartProvider cartProvider;
    late MockStorageService mockStorage;
    late Product testProduct1;
    late Product testProduct2;
    late DateTime testDate;

    setUp(() {
      mockStorage = MockStorageService();
      cartProvider = CartProvider(mockStorage);
      testDate = DateTime(2024, 1, 15);

      testProduct1 = Product(
        id: 'product-1',
        name: 'Test Sofa',
        description: 'A comfortable sofa',
        price: 999.99,
        imageUrl: 'https://example.com/sofa.jpg',
        category: ProductCategory.furniture,
        createdAt: testDate,
      );

      testProduct2 = Product(
        id: 'product-2',
        name: 'Test Lamp',
        description: 'A bright lamp',
        price: 149.99,
        imageUrl: 'https://example.com/lamp.jpg',
        category: ProductCategory.lighting,
        createdAt: testDate,
      );
    });

    test('initial state is empty', () {
      expect(cartProvider.isEmpty, isTrue);
      expect(cartProvider.itemCount, 0);
      expect(cartProvider.totalQuantity, 0);
      expect(cartProvider.subtotal, 0);
    });

    test('addToCart adds new product', () async {
      await cartProvider.addToCart(testProduct1);

      expect(cartProvider.isEmpty, isFalse);
      expect(cartProvider.itemCount, 1);
      expect(cartProvider.totalQuantity, 1);
      expect(cartProvider.isInCart('product-1'), isTrue);
    });

    test('addToCart increases quantity for existing product', () async {
      await cartProvider.addToCart(testProduct1);
      await cartProvider.addToCart(testProduct1);

      expect(cartProvider.itemCount, 1);
      expect(cartProvider.totalQuantity, 2);
      expect(cartProvider.getQuantityInCart('product-1'), 2);
    });

    test('addToCart with custom quantity', () async {
      await cartProvider.addToCart(testProduct1, quantity: 3);

      expect(cartProvider.totalQuantity, 3);
      expect(cartProvider.getQuantityInCart('product-1'), 3);
    });

    test('subtotal calculates correctly', () async {
      await cartProvider.addToCart(testProduct1); // 999.99
      await cartProvider.addToCart(testProduct2,
          quantity: 2); // 149.99 * 2 = 299.98

      expect(cartProvider.subtotal, closeTo(1299.97, 0.01));
    });

    test('tax is 8% of subtotal', () async {
      await cartProvider.addToCart(testProduct1); // 999.99

      expect(cartProvider.tax, closeTo(79.9992, 0.01));
    });

    test('total is subtotal plus tax', () async {
      await cartProvider.addToCart(testProduct1); // 999.99
      final expectedTotal = 999.99 + (999.99 * 0.08);

      expect(cartProvider.total, closeTo(expectedTotal, 0.01));
    });

    test('removeFromCart removes item', () async {
      await cartProvider.addToCart(testProduct1);
      final itemId = cartProvider.items.first.id;

      await cartProvider.removeFromCart(itemId);

      expect(cartProvider.isEmpty, isTrue);
      expect(cartProvider.isInCart('product-1'), isFalse);
    });

    test('updateQuantity changes item quantity', () async {
      await cartProvider.addToCart(testProduct1);
      final itemId = cartProvider.items.first.id;

      await cartProvider.updateQuantity(itemId, 5);

      expect(cartProvider.getQuantityInCart('product-1'), 5);
    });

    test('updateQuantity with 0 removes item', () async {
      await cartProvider.addToCart(testProduct1);
      final itemId = cartProvider.items.first.id;

      await cartProvider.updateQuantity(itemId, 0);

      expect(cartProvider.isEmpty, isTrue);
    });

    test('incrementQuantity increases by 1', () async {
      await cartProvider.addToCart(testProduct1, quantity: 2);
      final itemId = cartProvider.items.first.id;

      await cartProvider.incrementQuantity(itemId);

      expect(cartProvider.getQuantityInCart('product-1'), 3);
    });

    test('decrementQuantity decreases by 1', () async {
      await cartProvider.addToCart(testProduct1, quantity: 3);
      final itemId = cartProvider.items.first.id;

      await cartProvider.decrementQuantity(itemId);

      expect(cartProvider.getQuantityInCart('product-1'), 2);
    });

    test('decrementQuantity to 0 removes item', () async {
      await cartProvider.addToCart(testProduct1, quantity: 1);
      final itemId = cartProvider.items.first.id;

      await cartProvider.decrementQuantity(itemId);

      expect(cartProvider.isEmpty, isTrue);
    });

    test('clearCart removes all items', () async {
      await cartProvider.addToCart(testProduct1);
      await cartProvider.addToCart(testProduct2);

      await cartProvider.clearCart();

      expect(cartProvider.isEmpty, isTrue);
      expect(cartProvider.itemCount, 0);
    });

    test('isInCart returns correct value', () async {
      await cartProvider.addToCart(testProduct1);

      expect(cartProvider.isInCart('product-1'), isTrue);
      expect(cartProvider.isInCart('product-2'), isFalse);
    });

    test('getQuantityInCart returns 0 for non-existent product', () {
      expect(cartProvider.getQuantityInCart('non-existent'), 0);
    });

    test('loadCart loads items from storage', () async {
      // Add items first
      await cartProvider.addToCart(testProduct1);
      await cartProvider.addToCart(testProduct2);

      // Create new provider with same storage
      final newProvider = CartProvider(mockStorage);
      await newProvider.loadCart();

      expect(newProvider.itemCount, 2);
    });
  });
}
