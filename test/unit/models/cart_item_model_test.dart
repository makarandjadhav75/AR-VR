import 'package:flutter_test/flutter_test.dart';
import 'package:ar_vr/data/models/product_model.dart';
import 'package:ar_vr/data/models/cart_item_model.dart';

void main() {
  group('CartItem Model Tests', () {
    late Product testProduct;
    late CartItem testCartItem;
    late DateTime testDate;

    setUp(() {
      testDate = DateTime(2024, 1, 15);
      testProduct = Product(
        id: 'product-123',
        name: 'Test Chair',
        description: 'A comfortable chair',
        price: 299.99,
        imageUrl: 'https://example.com/chair.jpg',
        category: ProductCategory.furniture,
        createdAt: testDate,
      );

      testCartItem = CartItem(
        id: 'cart-item-1',
        product: testProduct,
        quantity: 2,
        addedAt: testDate,
      );
    });

    test('should create CartItem with required fields', () {
      expect(testCartItem.id, 'cart-item-1');
      expect(testCartItem.product, testProduct);
      expect(testCartItem.quantity, 2);
      expect(testCartItem.addedAt, testDate);
    });

    test('totalPrice calculates correctly', () {
      // 299.99 * 2 = 599.98
      expect(testCartItem.totalPrice, 599.98);
    });

    test('totalPrice with quantity 1', () {
      final singleItem = testCartItem.copyWith(quantity: 1);
      expect(singleItem.totalPrice, 299.99);
    });

    test('totalPrice with higher quantity', () {
      final multiItem = testCartItem.copyWith(quantity: 5);
      expect(multiItem.totalPrice, 1499.95);
    });

    test('toJson and fromJson work correctly', () {
      final json = testCartItem.toJson();
      final recreatedItem = CartItem.fromJson(json);

      expect(recreatedItem.id, testCartItem.id);
      expect(recreatedItem.product.id, testCartItem.product.id);
      expect(recreatedItem.quantity, testCartItem.quantity);
      expect(recreatedItem.addedAt.year, testCartItem.addedAt.year);
      expect(recreatedItem.addedAt.month, testCartItem.addedAt.month);
      expect(recreatedItem.addedAt.day, testCartItem.addedAt.day);
    });

    test('copyWith creates new instance with updated values', () {
      final updatedItem = testCartItem.copyWith(quantity: 5);

      expect(updatedItem.quantity, 5);
      expect(updatedItem.id, testCartItem.id);
      expect(updatedItem.product, testCartItem.product);
    });

    test('copyWith can update product', () {
      final newProduct = Product(
        id: 'product-456',
        name: 'New Product',
        description: 'New description',
        price: 199.99,
        imageUrl: 'https://example.com/new.jpg',
        category: ProductCategory.electronics,
        createdAt: testDate,
      );

      final updatedItem = testCartItem.copyWith(product: newProduct);

      expect(updatedItem.product.id, 'product-456');
      expect(updatedItem.product.name, 'New Product');
      expect(updatedItem.id, testCartItem.id);
    });

    test('equality is based on id', () {
      final sameIdItem = CartItem(
        id: 'cart-item-1',
        product: testProduct,
        quantity: 10,
        addedAt: DateTime.now(),
      );

      expect(testCartItem == sameIdItem, isTrue);
      expect(testCartItem.hashCode, sameIdItem.hashCode);
    });

    test('different ids are not equal', () {
      final differentIdItem = CartItem(
        id: 'cart-item-2',
        product: testProduct,
        quantity: 2,
        addedAt: testDate,
      );

      expect(testCartItem == differentIdItem, isFalse);
    });
  });
}
