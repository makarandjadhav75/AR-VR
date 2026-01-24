import 'package:flutter_test/flutter_test.dart';
import 'package:ar_vr/data/models/product_model.dart';

void main() {
  group('Product Model Tests', () {
    late Product testProduct;
    late DateTime testDate;

    setUp(() {
      testDate = DateTime(2024, 1, 15);
      testProduct = Product(
        id: 'test-123',
        name: 'Test Sofa',
        description: 'A comfortable test sofa',
        price: 999.99,
        originalPrice: 1299.99,
        imageUrl: 'https://example.com/sofa.jpg',
        galleryImages: ['img1.jpg', 'img2.jpg'],
        category: ProductCategory.furniture,
        arAssetType: ARAssetType.model3D,
        arAssetUrl: 'https://example.com/model.glb',
        dimensions: const ProductDimensions(
          width: 2.0,
          height: 0.9,
          depth: 1.0,
        ),
        rating: 4.5,
        reviewCount: 100,
        inStock: true,
        stockQuantity: 10,
        tags: ['modern', 'comfortable'],
        createdAt: testDate,
      );
    });

    test('should create Product with required fields', () {
      expect(testProduct.id, 'test-123');
      expect(testProduct.name, 'Test Sofa');
      expect(testProduct.price, 999.99);
      expect(testProduct.category, ProductCategory.furniture);
    });

    test('hasDiscount returns true when originalPrice > price', () {
      expect(testProduct.hasDiscount, isTrue);
    });

    test('hasDiscount returns false when no originalPrice', () {
      final productWithoutDiscount = Product(
        id: 'test-456',
        name: 'No Discount Product',
        description: 'Test',
        price: 100.0,
        imageUrl: 'https://example.com/img.jpg',
        category: ProductCategory.electronics,
        createdAt: testDate,
      );
      expect(productWithoutDiscount.hasDiscount, isFalse);
    });

    test('discountPercentage calculates correctly', () {
      // (1299.99 - 999.99) / 1299.99 * 100 = 23.08%
      expect(testProduct.discountPercentage, 23.0);
    });

    test('discountPercentage returns 0 when no discount', () {
      final productWithoutDiscount = Product(
        id: 'test-456',
        name: 'No Discount Product',
        description: 'Test',
        price: 100.0,
        imageUrl: 'https://example.com/img.jpg',
        category: ProductCategory.electronics,
        createdAt: testDate,
      );
      expect(productWithoutDiscount.discountPercentage, 0);
    });

    test(
        'hasARSupport returns true when arAssetType is not none and arAssetUrl exists',
        () {
      expect(testProduct.hasARSupport, isTrue);
    });

    test('hasARSupport returns false when arAssetType is none', () {
      final productWithoutAR = Product(
        id: 'test-789',
        name: 'No AR Product',
        description: 'Test',
        price: 100.0,
        imageUrl: 'https://example.com/img.jpg',
        category: ProductCategory.electronics,
        arAssetType: ARAssetType.none,
        createdAt: testDate,
      );
      expect(productWithoutAR.hasARSupport, isFalse);
    });

    test('has3DModel returns true for model3D type', () {
      expect(testProduct.has3DModel, isTrue);
    });

    test('has3DModel returns false for image2D type', () {
      final product2D = testProduct.copyWith(arAssetType: ARAssetType.image2D);
      expect(product2D.has3DModel, isFalse);
    });

    test('toJson and fromJson work correctly', () {
      final json = testProduct.toJson();
      final recreatedProduct = Product.fromJson(json);

      expect(recreatedProduct.id, testProduct.id);
      expect(recreatedProduct.name, testProduct.name);
      expect(recreatedProduct.price, testProduct.price);
      expect(recreatedProduct.originalPrice, testProduct.originalPrice);
      expect(recreatedProduct.category, testProduct.category);
      expect(recreatedProduct.arAssetType, testProduct.arAssetType);
      expect(recreatedProduct.rating, testProduct.rating);
    });

    test('copyWith creates new instance with updated values', () {
      final updatedProduct = testProduct.copyWith(
        name: 'Updated Sofa',
        price: 799.99,
      );

      expect(updatedProduct.name, 'Updated Sofa');
      expect(updatedProduct.price, 799.99);
      expect(updatedProduct.id, testProduct.id);
      expect(updatedProduct.description, testProduct.description);
    });

    test('equality is based on id', () {
      final sameIdProduct = Product(
        id: 'test-123',
        name: 'Different Name',
        description: 'Different',
        price: 500.0,
        imageUrl: 'https://example.com/other.jpg',
        category: ProductCategory.decor,
        createdAt: testDate,
      );

      expect(testProduct == sameIdProduct, isTrue);
      expect(testProduct.hashCode, sameIdProduct.hashCode);
    });
  });

  group('ProductDimensions Tests', () {
    test('should create ProductDimensions with default unit', () {
      const dimensions = ProductDimensions(
        width: 1.5,
        height: 2.0,
        depth: 0.5,
      );

      expect(dimensions.width, 1.5);
      expect(dimensions.height, 2.0);
      expect(dimensions.depth, 0.5);
      expect(dimensions.unit, 'm');
    });

    test('formatted returns correct string', () {
      const dimensions = ProductDimensions(
        width: 1.5,
        height: 2.0,
        depth: 0.5,
        unit: 'cm',
      );

      expect(dimensions.formatted, '1.5 x 2.0 x 0.5 cm');
    });

    test('toJson and fromJson work correctly', () {
      const dimensions = ProductDimensions(
        width: 1.5,
        height: 2.0,
        depth: 0.5,
        unit: 'ft',
      );

      final json = dimensions.toJson();
      final recreated = ProductDimensions.fromJson(json);

      expect(recreated.width, dimensions.width);
      expect(recreated.height, dimensions.height);
      expect(recreated.depth, dimensions.depth);
      expect(recreated.unit, dimensions.unit);
    });
  });

  group('ProductCategory Enum Tests', () {
    test('should have all expected categories', () {
      expect(ProductCategory.values.length, 6);
      expect(ProductCategory.values, contains(ProductCategory.furniture));
      expect(ProductCategory.values, contains(ProductCategory.electronics));
      expect(ProductCategory.values, contains(ProductCategory.decor));
      expect(ProductCategory.values, contains(ProductCategory.lighting));
      expect(ProductCategory.values, contains(ProductCategory.appliances));
      expect(ProductCategory.values, contains(ProductCategory.outdoor));
    });
  });

  group('ARAssetType Enum Tests', () {
    test('should have all expected types', () {
      expect(ARAssetType.values.length, 3);
      expect(ARAssetType.values, contains(ARAssetType.none));
      expect(ARAssetType.values, contains(ARAssetType.image2D));
      expect(ARAssetType.values, contains(ARAssetType.model3D));
    });
  });
}
