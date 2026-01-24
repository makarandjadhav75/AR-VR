import 'package:flutter_test/flutter_test.dart';
import 'package:ar_vr/data/models/product_model.dart';
import 'package:ar_vr/features/wishlist/providers/wishlist_provider.dart';
import '../../helpers/mock_storage_service.dart';

void main() {
  group('WishlistProvider Tests', () {
    late WishlistProvider wishlistProvider;
    late MockStorageService mockStorage;
    late Product testProduct1;
    late Product testProduct2;
    late DateTime testDate;

    setUp(() {
      mockStorage = MockStorageService();
      wishlistProvider = WishlistProvider(mockStorage);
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
      expect(wishlistProvider.isEmpty, isTrue);
      expect(wishlistProvider.itemCount, 0);
    });

    test('addToWishlist adds product', () async {
      await wishlistProvider.addToWishlist(testProduct1);

      expect(wishlistProvider.isEmpty, isFalse);
      expect(wishlistProvider.itemCount, 1);
      expect(wishlistProvider.isInWishlist('product-1'), isTrue);
    });

    test('addToWishlist does not add duplicate', () async {
      await wishlistProvider.addToWishlist(testProduct1);
      await wishlistProvider.addToWishlist(testProduct1);

      expect(wishlistProvider.itemCount, 1);
    });

    test('removeFromWishlist removes product', () async {
      await wishlistProvider.addToWishlist(testProduct1);
      await wishlistProvider.removeFromWishlist('product-1');

      expect(wishlistProvider.isEmpty, isTrue);
      expect(wishlistProvider.isInWishlist('product-1'), isFalse);
    });

    test('toggleWishlist adds product if not in wishlist', () async {
      await wishlistProvider.toggleWishlist(testProduct1);

      expect(wishlistProvider.isInWishlist('product-1'), isTrue);
    });

    test('toggleWishlist removes product if already in wishlist', () async {
      await wishlistProvider.addToWishlist(testProduct1);
      await wishlistProvider.toggleWishlist(testProduct1);

      expect(wishlistProvider.isInWishlist('product-1'), isFalse);
    });

    test('isInWishlist returns correct value', () async {
      await wishlistProvider.addToWishlist(testProduct1);

      expect(wishlistProvider.isInWishlist('product-1'), isTrue);
      expect(wishlistProvider.isInWishlist('product-2'), isFalse);
    });

    test('clearWishlist removes all items', () async {
      await wishlistProvider.addToWishlist(testProduct1);
      await wishlistProvider.addToWishlist(testProduct2);

      await wishlistProvider.clearWishlist();

      expect(wishlistProvider.isEmpty, isTrue);
      expect(wishlistProvider.itemCount, 0);
    });

    test('productIds returns list of product IDs', () async {
      await wishlistProvider.addToWishlist(testProduct1);
      await wishlistProvider.addToWishlist(testProduct2);

      expect(wishlistProvider.productIds, contains('product-1'));
      expect(wishlistProvider.productIds, contains('product-2'));
      expect(wishlistProvider.productIds.length, 2);
    });

    test('products returns list of Product objects', () async {
      await wishlistProvider.addToWishlist(testProduct1);
      await wishlistProvider.addToWishlist(testProduct2);

      expect(wishlistProvider.products.length, 2);
      expect(wishlistProvider.products.any((p) => p.id == 'product-1'), isTrue);
      expect(wishlistProvider.products.any((p) => p.id == 'product-2'), isTrue);
    });
  });
}
