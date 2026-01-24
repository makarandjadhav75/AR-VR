import '../models/models.dart';

class MockDataService {
  static final List<Product> _products = [
    Product(
      id: '1',
      name: 'Modern Leather Sofa',
      description:
          'Elegant 3-seater leather sofa with premium Italian leather upholstery. Features deep cushioning and solid wood frame for lasting comfort and durability.',
      price: 1299.99,
      originalPrice: 1599.99,
      imageUrl:
          'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=800',
      galleryImages: [
        'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=800',
        'https://images.unsplash.com/photo-1550254478-ead40cc54513?w=800',
        'https://images.unsplash.com/photo-1493663284031-b7e3aefcae8e?w=800',
      ],
      category: ProductCategory.furniture,
      arAssetType: ARAssetType.model3D,
      arAssetUrl: 'https://modelviewer.dev/shared-assets/models/Astronaut.glb',
      dimensions:
          const ProductDimensions(width: 2.2, height: 0.85, depth: 0.95),
      rating: 4.8,
      reviewCount: 256,
      inStock: true,
      stockQuantity: 15,
      tags: ['sofa', 'leather', 'modern', 'living room'],
      specifications: {
        'Material': 'Italian Leather',
        'Frame': 'Solid Wood',
        'Seating Capacity': '3',
        'Weight': '75 kg',
      },
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    ),
    Product(
      id: '2',
      name: 'Minimalist Coffee Table',
      description:
          'Scandinavian-inspired coffee table with clean lines and natural oak finish. Perfect centerpiece for modern living spaces.',
      price: 349.99,
      imageUrl:
          'https://images.unsplash.com/photo-1533090481720-856c6e3c1fdc?w=800',
      galleryImages: [
        'https://images.unsplash.com/photo-1533090481720-856c6e3c1fdc?w=800',
        'https://images.unsplash.com/photo-1532372320572-cda25653a26d?w=800',
      ],
      category: ProductCategory.furniture,
      arAssetType: ARAssetType.model3D,
      arAssetUrl: 'https://modelviewer.dev/shared-assets/models/Astronaut.glb',
      dimensions: const ProductDimensions(width: 1.2, height: 0.45, depth: 0.6),
      rating: 4.6,
      reviewCount: 189,
      inStock: true,
      stockQuantity: 32,
      tags: ['table', 'coffee table', 'minimalist', 'scandinavian'],
      createdAt: DateTime.now().subtract(const Duration(days: 45)),
    ),
    Product(
      id: '3',
      name: 'Smart LED Floor Lamp',
      description:
          'WiFi-enabled floor lamp with adjustable color temperature and brightness. Compatible with Alexa and Google Home.',
      price: 189.99,
      originalPrice: 229.99,
      imageUrl:
          'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?w=800',
      galleryImages: [
        'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?w=800',
      ],
      category: ProductCategory.lighting,
      arAssetType: ARAssetType.image2D,
      arAssetUrl:
          'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?w=800',
      dimensions: const ProductDimensions(width: 0.3, height: 1.65, depth: 0.3),
      rating: 4.4,
      reviewCount: 423,
      inStock: true,
      stockQuantity: 67,
      tags: ['lamp', 'smart home', 'LED', 'floor lamp'],
      specifications: {
        'Wattage': '15W LED',
        'Color Temperature': '2700K-6500K',
        'Connectivity': 'WiFi, Bluetooth',
        'Voice Control': 'Alexa, Google Home',
      },
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
    ),
    Product(
      id: '4',
      name: 'Ergonomic Office Chair',
      description:
          'Premium ergonomic chair with lumbar support, adjustable armrests, and breathable mesh back. Perfect for long work sessions.',
      price: 549.99,
      originalPrice: 699.99,
      imageUrl:
          'https://images.unsplash.com/photo-1580480055273-228ff5388ef8?w=800',
      galleryImages: [
        'https://images.unsplash.com/photo-1580480055273-228ff5388ef8?w=800',
        'https://images.unsplash.com/photo-1589384267710-7a170981ca78?w=800',
      ],
      category: ProductCategory.furniture,
      arAssetType: ARAssetType.model3D,
      arAssetUrl: 'https://modelviewer.dev/shared-assets/models/Astronaut.glb',
      dimensions:
          const ProductDimensions(width: 0.68, height: 1.15, depth: 0.68),
      rating: 4.9,
      reviewCount: 892,
      inStock: true,
      stockQuantity: 23,
      tags: ['chair', 'office', 'ergonomic', 'mesh'],
      specifications: {
        'Material': 'Mesh & Aluminum',
        'Max Weight Capacity': '150 kg',
        'Adjustable Height': '43-53 cm',
        'Warranty': '5 years',
      },
      createdAt: DateTime.now().subtract(const Duration(days: 60)),
    ),
    Product(
      id: '5',
      name: 'Ceramic Plant Pot Set',
      description:
          'Set of 3 handcrafted ceramic pots in varying sizes. Features drainage holes and matching saucers.',
      price: 79.99,
      imageUrl:
          'https://images.unsplash.com/photo-1485955900006-10f4d324d411?w=800',
      galleryImages: [
        'https://images.unsplash.com/photo-1485955900006-10f4d324d411?w=800',
      ],
      category: ProductCategory.decor,
      arAssetType: ARAssetType.image2D,
      arAssetUrl:
          'https://images.unsplash.com/photo-1485955900006-10f4d324d411?w=800',
      dimensions:
          const ProductDimensions(width: 0.25, height: 0.3, depth: 0.25),
      rating: 4.3,
      reviewCount: 156,
      inStock: true,
      stockQuantity: 89,
      tags: ['pot', 'ceramic', 'plants', 'decor'],
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
    ),
    Product(
      id: '6',
      name: '4K Smart TV 55"',
      description:
          'Ultra HD Smart TV with HDR10+, Dolby Vision, and built-in streaming apps. Slim bezel design for immersive viewing.',
      price: 799.99,
      originalPrice: 999.99,
      imageUrl:
          'https://images.unsplash.com/photo-1593359677879-a4bb92f829d1?w=800',
      galleryImages: [
        'https://images.unsplash.com/photo-1593359677879-a4bb92f829d1?w=800',
      ],
      category: ProductCategory.electronics,
      arAssetType: ARAssetType.image2D,
      arAssetUrl:
          'https://images.unsplash.com/photo-1593359677879-a4bb92f829d1?w=800',
      dimensions:
          const ProductDimensions(width: 1.23, height: 0.71, depth: 0.06),
      rating: 4.7,
      reviewCount: 1245,
      inStock: true,
      stockQuantity: 45,
      tags: ['TV', 'smart TV', '4K', 'electronics'],
      specifications: {
        'Resolution': '3840 x 2160',
        'HDR': 'HDR10+, Dolby Vision',
        'Refresh Rate': '120Hz',
        'Smart Platform': 'Android TV',
      },
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
    ),
    Product(
      id: '7',
      name: 'Wooden Bookshelf',
      description:
          'Solid walnut bookshelf with 5 adjustable shelves. Industrial design with metal accents.',
      price: 429.99,
      imageUrl:
          'https://images.unsplash.com/photo-1594620302200-9a762244a156?w=800',
      galleryImages: [
        'https://images.unsplash.com/photo-1594620302200-9a762244a156?w=800',
      ],
      category: ProductCategory.furniture,
      arAssetType: ARAssetType.model3D,
      arAssetUrl: 'https://modelviewer.dev/shared-assets/models/Astronaut.glb',
      dimensions: const ProductDimensions(width: 0.9, height: 1.8, depth: 0.35),
      rating: 4.5,
      reviewCount: 234,
      inStock: true,
      stockQuantity: 18,
      tags: ['bookshelf', 'storage', 'walnut', 'industrial'],
      createdAt: DateTime.now().subtract(const Duration(days: 25)),
    ),
    Product(
      id: '8',
      name: 'Outdoor Patio Set',
      description:
          '4-piece outdoor furniture set including 2 chairs, loveseat, and coffee table. Weather-resistant wicker with cushions.',
      price: 899.99,
      originalPrice: 1199.99,
      imageUrl:
          'https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?w=800',
      galleryImages: [
        'https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?w=800',
      ],
      category: ProductCategory.outdoor,
      arAssetType: ARAssetType.model3D,
      arAssetUrl: 'https://modelviewer.dev/shared-assets/models/Astronaut.glb',
      dimensions: const ProductDimensions(width: 2.5, height: 0.8, depth: 2.0),
      rating: 4.6,
      reviewCount: 178,
      inStock: true,
      stockQuantity: 12,
      tags: ['outdoor', 'patio', 'wicker', 'furniture set'],
      createdAt: DateTime.now().subtract(const Duration(days: 35)),
    ),
    Product(
      id: '9',
      name: 'Abstract Wall Art',
      description:
          'Large canvas print featuring contemporary abstract design. Ready to hang with included hardware.',
      price: 149.99,
      imageUrl:
          'https://images.unsplash.com/photo-1549887534-1541e9326642?w=800',
      galleryImages: [
        'https://images.unsplash.com/photo-1549887534-1541e9326642?w=800',
      ],
      category: ProductCategory.decor,
      arAssetType: ARAssetType.image2D,
      arAssetUrl:
          'https://images.unsplash.com/photo-1549887534-1541e9326642?w=800',
      dimensions: const ProductDimensions(width: 1.2, height: 0.8, depth: 0.04),
      rating: 4.2,
      reviewCount: 89,
      inStock: true,
      stockQuantity: 56,
      tags: ['art', 'wall art', 'canvas', 'abstract'],
      createdAt: DateTime.now().subtract(const Duration(days: 40)),
    ),
    Product(
      id: '10',
      name: 'Robot Vacuum Cleaner',
      description:
          'Smart robot vacuum with LiDAR navigation, auto-empty dock, and app control. Cleans carpets and hard floors.',
      price: 599.99,
      originalPrice: 749.99,
      imageUrl:
          'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=800',
      galleryImages: [
        'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=800',
      ],
      category: ProductCategory.appliances,
      arAssetType: ARAssetType.model3D,
      arAssetUrl: 'https://modelviewer.dev/shared-assets/models/Astronaut.glb',
      dimensions:
          const ProductDimensions(width: 0.35, height: 0.1, depth: 0.35),
      rating: 4.8,
      reviewCount: 567,
      inStock: true,
      stockQuantity: 34,
      tags: ['vacuum', 'robot', 'smart home', 'cleaning'],
      specifications: {
        'Battery Life': '180 minutes',
        'Suction Power': '2700Pa',
        'Dustbin Capacity': '400ml',
        'Navigation': 'LiDAR',
      },
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
  ];

  List<Product> getProducts({
    int page = 1,
    int limit = 20,
    ProductCategory? category,
    String? search,
    String? sortBy,
    bool? hasARSupport,
  }) {
    var filtered = List<Product>.from(_products);

    if (category != null) {
      filtered = filtered.where((p) => p.category == category).toList();
    }

    if (search != null && search.isNotEmpty) {
      final query = search.toLowerCase();
      filtered = filtered
          .where((p) =>
              p.name.toLowerCase().contains(query) ||
              p.description.toLowerCase().contains(query) ||
              p.tags.any((tag) => tag.toLowerCase().contains(query)))
          .toList();
    }

    if (hasARSupport == true) {
      filtered = filtered.where((p) => p.hasARSupport).toList();
    }

    if (sortBy != null) {
      switch (sortBy) {
        case 'price_asc':
          filtered.sort((a, b) => a.price.compareTo(b.price));
          break;
        case 'price_desc':
          filtered.sort((a, b) => b.price.compareTo(a.price));
          break;
        case 'rating':
          filtered.sort((a, b) => b.rating.compareTo(a.rating));
          break;
        case 'newest':
          filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          break;
      }
    }

    final startIndex = (page - 1) * limit;
    if (startIndex >= filtered.length) return [];

    final endIndex = (startIndex + limit).clamp(0, filtered.length);
    return filtered.sublist(startIndex, endIndex);
  }

  Product? getProductById(String id) {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  List<Product> getRelatedProducts(String productId, {int limit = 4}) {
    final product = getProductById(productId);
    if (product == null) return [];

    return _products
        .where((p) => p.id != productId && p.category == product.category)
        .take(limit)
        .toList();
  }

  List<Product> getFeaturedProducts({int limit = 6}) {
    return _products.where((p) => p.rating >= 4.5).take(limit).toList();
  }

  List<Product> getARProducts({int limit = 10}) {
    return _products.where((p) => p.hasARSupport).take(limit).toList();
  }

  List<ProductCategory> getCategories() {
    return ProductCategory.values;
  }
}
