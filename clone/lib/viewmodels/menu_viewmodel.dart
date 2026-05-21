import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/product_service.dart';

class MenuViewModel extends ChangeNotifier {
  List<CategoryModel> _categories = [];
  List<Product> _products = [];
  String _selectedCategoryId = 'tra-trai-cay';

  String _selectedIce = 'Đủ';
  String _selectedSize = 'Tiêu chuẩn';
  int _quantity = 1;

  bool _isLoading = false;
  String? _error;

  List<CategoryModel> get categories => _categories;
  List<Product> get products =>
      _products.where((p) => p.categoryId == _selectedCategoryId).toList();
  List<Product> get hotProducts => _products.where((p) => p.isHot).toList();
  String get selectedCategoryId => _selectedCategoryId;

  String get selectedIce => _selectedIce;
  String get selectedSize => _selectedSize;
  int get quantity => _quantity;
  bool get isLoading => _isLoading;
  String? get error => _error;

  MenuViewModel() {
    _loadData();
  }

  Future<void> _loadData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Load categories
      _categories = [
        CategoryModel(id: 'tra-trai-cay', name: 'Trà trái cây', count: 5),
        CategoryModel(id: 'sua-chua', name: 'Sữa chua', count: 3),
        CategoryModel(id: 'cafe', name: 'Cafe', count: 4),
      ];

      // Fetch products từ service
      _products = await ProductService.fetchProducts();
      _isLoading = false;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
    }
    notifyListeners();
  }

  void selectCategory(String id) {
    _selectedCategoryId = id;
    notifyListeners();
  }

  void setIce(String value) {
    _selectedIce = value;
    notifyListeners();
  }

  void setSize(String value) {
    _selectedSize = value;
    notifyListeners();
  }

  void updateQuantity(int amount) {
    _quantity += amount;
    if (_quantity < 1) _quantity = 1;
    notifyListeners();
  }

  void resetModalState() {
    _selectedIce = 'Đủ';
    _selectedSize = 'Tiêu chuẩn';
    _quantity = 1;
  }
}
