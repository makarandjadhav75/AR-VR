import 'package:flutter/foundation.dart';
import '../../../data/models/models.dart';
import '../../../data/services/services.dart';

class ProductProvider extends ChangeNotifier {
  final MockDataService _dataService = MockDataService();

  List<Product> _products = [];
  List<Product> _featuredProducts = [];
  List<Product> _arProducts = [];
  Product? _selectedProduct;
  List<Product> _relatedProducts = [];
  
  bool _isLoading = false;
  String? _error;
  
  ProductCategory? _selectedCategory;
  String _searchQuery = '';
  String _sortBy = 'newest';
  int _currentPage = 1;
  bool _hasMore = true;

  // Getters
  List<Product> get products => _products;
  List<Product> get featuredProducts => _featuredProducts;
  List<Product> get arProducts => _arProducts;
  Product? get selectedProduct => _selectedProduct;
  List<Product> get relatedProducts => _relatedProducts;
  bool get isLoading => _isLoading;
  String? get error => _error;
  ProductCategory? get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  String get sortBy => _sortBy;
  bool get hasMore => _hasMore;

  Future<void> loadProducts({bool refresh = false}) async {
    if (_isLoading) return;

    if (refresh) {
      _currentPage = 1;
      _hasMore = true;
      _products = [];
    }

    if (!_hasMore) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newProducts = _dataService.getProducts(
        page: _currentPage,
        category: _selectedCategory,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        sortBy: _sortBy,
      );

      if (newProducts.isEmpty) {
        _hasMore = false;
      } else {
        _products.addAll(newProducts);
        _currentPage++;
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadFeaturedProducts() async {
    _featuredProducts = _dataService.getFeaturedProducts();
    notifyListeners();
  }

  Future<void> loadARProducts() async {
    _arProducts = _dataService.getARProducts();
    notifyListeners();
  }

  Future<void> selectProduct(String productId) async {
    _isLoading = true;
    notifyListeners();

    _selectedProduct = _dataService.getProductById(productId);
    _relatedProducts = _dataService.getRelatedProducts(productId);

    _isLoading = false;
    notifyListeners();
  }

  void clearSelectedProduct() {
    _selectedProduct = null;
    _relatedProducts = [];
    notifyListeners();
  }

  void setCategory(ProductCategory? category) {
    if (_selectedCategory != category) {
      _selectedCategory = category;
      loadProducts(refresh: true);
    }
  }

  void setSearchQuery(String query) {
    if (_searchQuery != query) {
      _searchQuery = query;
      loadProducts(refresh: true);
    }
  }

  void setSortBy(String sort) {
    if (_sortBy != sort) {
      _sortBy = sort;
      loadProducts(refresh: true);
    }
  }

  void clearFilters() {
    _selectedCategory = null;
    _searchQuery = '';
    _sortBy = 'newest';
    loadProducts(refresh: true);
  }

  List<ProductCategory> getCategories() {
    return _dataService.getCategories();
  }
}
