import 'package:flutter_test/flutter_test.dart';
import 'package:ar_vr/data/models/product_model.dart';
import 'package:ar_vr/data/services/mock_data_service.dart';

void main() {
  group('MockDataService Tests', () {
    late MockDataService dataService;

    setUp(() {
      dataService = MockDataService();
    });

    test('getProducts returns non-empty list', () {
      final products = dataService.getProducts();

      expect(products, isNotEmpty);
      expect(products, isA<List<Product>>());
    });

    test('getProductById returns correct product', () {
      final products = dataService.getProducts();
      final firstProduct = products.first;

      final foundProduct = dataService.getProductById(firstProduct.id);

      expect(foundProduct, isNotNull);
      expect(foundProduct!.id, firstProduct.id);
      expect(foundProduct.name, firstProduct.name);
    });

    test('getProductById returns null for non-existent id', () {
      final product = dataService.getProductById('non-existent-id');

      expect(product, isNull);
    });

    test('getProducts with category filter returns filtered products', () {
      final furnitureProducts =
          dataService.getProducts(category: ProductCategory.furniture);

      expect(furnitureProducts, isNotEmpty);
      for (final product in furnitureProducts) {
        expect(product.category, ProductCategory.furniture);
      }
    });

    test('getARProducts returns only products with AR support', () {
      final arProducts = dataService.getARProducts();

      for (final product in arProducts) {
        expect(product.hasARSupport, isTrue);
      }
    });

    test('getProducts with hasARSupport filter returns AR products', () {
      final arProducts = dataService.getProducts(hasARSupport: true);

      for (final product in arProducts) {
        expect(product.hasARSupport, isTrue);
      }
    });

    test('getProducts with search finds products by name', () {
      final products = dataService.getProducts();
      final firstProductName = products.first.name;
      final searchTerm = firstProductName.split(' ').first;

      final results = dataService.getProducts(search: searchTerm);

      expect(results, isNotEmpty);
    });

    test('getProducts with search returns empty for no match', () {
      final results = dataService.getProducts(search: 'xyznonexistent123');

      expect(results, isEmpty);
    });

    test('getFeaturedProducts returns limited products', () {
      final featured = dataService.getFeaturedProducts(limit: 3);

      expect(featured.length, lessThanOrEqualTo(3));
    });

    test('getFeaturedProducts returns high-rated products', () {
      final featured = dataService.getFeaturedProducts();

      for (final product in featured) {
        expect(product.rating, greaterThanOrEqualTo(4.5));
      }
    });

    test('all products have required fields', () {
      final products = dataService.getProducts();

      for (final product in products) {
        expect(product.id, isNotEmpty);
        expect(product.name, isNotEmpty);
        expect(product.description, isNotEmpty);
        expect(product.price, greaterThan(0));
        expect(product.imageUrl, isNotEmpty);
      }
    });

    test('products with AR support have valid arAssetUrl', () {
      final arProducts = dataService.getARProducts();

      for (final product in arProducts) {
        expect(product.arAssetUrl, isNotNull);
        expect(product.arAssetUrl, isNotEmpty);
      }
    });

    test('getRelatedProducts returns products in same category', () {
      final products = dataService.getProducts();
      final firstProduct = products.first;

      final related = dataService.getRelatedProducts(firstProduct.id);

      for (final product in related) {
        expect(product.category, firstProduct.category);
        expect(product.id, isNot(firstProduct.id));
      }
    });

    test('getRelatedProducts respects limit', () {
      final products = dataService.getProducts();
      final firstProduct = products.first;

      final related = dataService.getRelatedProducts(firstProduct.id, limit: 2);

      expect(related.length, lessThanOrEqualTo(2));
    });

    test('getCategories returns all categories', () {
      final categories = dataService.getCategories();

      expect(categories, ProductCategory.values);
      expect(categories.length, 6);
    });

    test('getProducts with sortBy price_asc sorts correctly', () {
      final products = dataService.getProducts(sortBy: 'price_asc');

      for (int i = 0; i < products.length - 1; i++) {
        expect(products[i].price, lessThanOrEqualTo(products[i + 1].price));
      }
    });

    test('getProducts with sortBy price_desc sorts correctly', () {
      final products = dataService.getProducts(sortBy: 'price_desc');

      for (int i = 0; i < products.length - 1; i++) {
        expect(products[i].price, greaterThanOrEqualTo(products[i + 1].price));
      }
    });

    test('getProducts with sortBy rating sorts correctly', () {
      final products = dataService.getProducts(sortBy: 'rating');

      for (int i = 0; i < products.length - 1; i++) {
        expect(
            products[i].rating, greaterThanOrEqualTo(products[i + 1].rating));
      }
    });

    test('getProducts with pagination works correctly', () {
      final page1 = dataService.getProducts(page: 1, limit: 3);
      final page2 = dataService.getProducts(page: 2, limit: 3);

      expect(page1.length, 3);
      expect(page2.length, lessThanOrEqualTo(3));

      // Ensure no overlap
      final page1Ids = page1.map((p) => p.id).toSet();
      final page2Ids = page2.map((p) => p.id).toSet();
      expect(page1Ids.intersection(page2Ids), isEmpty);
    });
  });
}
