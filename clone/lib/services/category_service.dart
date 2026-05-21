import 'api_client.dart';

class Category {
  final String id;
  final String name;
  final int sortOrder;
  final bool isActive;

  Category({
    required this.id,
    required this.name,
    required this.sortOrder,
    required this.isActive,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      name: json['name'],
      sortOrder: json['sort_order'] ?? 0,
      isActive: json['is_active'] == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'sort_order': sortOrder,
      'is_active': isActive ? 1 : 0,
    };
  }
}

class CategoryService {
  // Get all categories
  static Future<List<Category>> fetchCategories() async {
    try {
      final response = await ApiClient.get('/categories');
      List<Category> categories = [];
      for (var category in response) {
        categories.add(Category.fromJson(category));
      }
      return categories;
    } catch (e) {
      throw Exception('Failed to fetch categories: $e');
    }
  }

  // Get category by ID
  static Future<Category> getCategoryById(String categoryId) async {
    try {
      final response = await ApiClient.get('/categories/$categoryId');
      return Category.fromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch category: $e');
    }
  }
}
