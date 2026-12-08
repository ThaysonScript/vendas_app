import 'package:flutter/material.dart';
import 'package:vendas_app/src/data/repositories/product/product_repository.dart';
import 'package:vendas_app/src/models/product_model.dart';

enum ProductSortOption {
  nameAscending,
  nameDescending,
  priceAscending,
  priceDescending,
}

class ProductViewModel extends ChangeNotifier {
  final ProductRepository _repository;

  List<ProductModel> _allProducts = [];
  List<ProductModel> _filteredProducts = [];

  bool _isLoading = false;
  String _currentCategory = 'Todos';
  ProductSortOption? _sortOption;

  ProductViewModel(this._repository);

  List<ProductModel> get products => _filteredProducts;
  bool get isLoading => _isLoading;
  String get currentCategory => _currentCategory;
  ProductSortOption? get sortOption => _sortOption;

  List<String> get categories {
    final cats = _allProducts.map((p) => p.category).toSet().toList();
    cats.insert(0, 'Todos');
    return cats;
  }

  Future<void> loadProducts() async {
    _isLoading = true;
    notifyListeners();

    _allProducts = await _repository.getAll();
    _applyFilters();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addProduct(ProductModel product) async {
    await _repository.add(product);
    await loadProducts();
  }

  Future<void> toggleFavorite(String productId) async {
    final index = _allProducts.indexWhere((p) => p.id == productId);
    if (index != -1) {
      final product = _allProducts[index];
      final updatedProduct = product.copyWith(isFavorite: !product.isFavorite);
      await _repository.update(updatedProduct);
      await loadProducts();
    }
  }

  void filterByCategory(String category) {
    _currentCategory = category;
    _applyFilters();
    notifyListeners();
  }

  void sortByName({bool ascending = true}) {
    _sortOption =
        ascending ? ProductSortOption.nameAscending : ProductSortOption.nameDescending;
    _sortProducts();
    notifyListeners();
  }

  void sortByPrice({bool ascending = true}) {
    _sortOption =
        ascending ? ProductSortOption.priceAscending : ProductSortOption.priceDescending;
    _sortProducts();
    notifyListeners();
  }

  void applySort(ProductSortOption option) {
    _sortOption = option;
    _sortProducts();
    notifyListeners();
  }

  void _applyFilters() {
    if (_currentCategory == 'Todos') {
      _filteredProducts = List.from(_allProducts);
    } else {
      _filteredProducts =
          _allProducts.where((p) => p.category == _currentCategory).toList();
    }
    _sortProducts();
  }

  void _sortProducts() {
    switch (_sortOption) {
      case null:
        return;
      case ProductSortOption.nameAscending:
        _filteredProducts.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
      case ProductSortOption.nameDescending:
        _filteredProducts.sort(
          (a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()),
        );
      case ProductSortOption.priceAscending:
        _filteredProducts.sort((a, b) => a.price.compareTo(b.price));
      case ProductSortOption.priceDescending:
        _filteredProducts.sort((a, b) => b.price.compareTo(a.price));
    }
  }
}
