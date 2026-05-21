import '../models/product.dart';
import 'api_client.dart';

class ProductService {
  static double _parsePrice(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  // Fetch all products from database
  static Future<List<Product>> fetchProducts() async {
    try {
      final response = await ApiClient.get('/products');
      List<Product> products = [];
      for (var product in response) {
        products.add(
          Product(
            id: product['id'],
            name: product['name'],
            description: product['description'] ?? '',
            oldPrice: _parsePrice(product['old_price']),
            newPrice: _parsePrice(product['new_price']),
            categoryId: product['category_id'],
            isHot: product['is_hot'] == 1 || product['is_hot'] == true,
            imageUrl: product['image_url'] ?? '',
          ),
        );
      }
      return products;
    } catch (e) {
      throw Exception('Failed to fetch products: $e');
    }
  }

  // Fetch products by category
  static Future<List<Product>> fetchProductsByCategory(
    String categoryId,
  ) async {
    try {
      final response = await ApiClient.get('/products/category/$categoryId');
      List<Product> products = [];
      for (var product in response) {
        products.add(
          Product(
            id: product['id'],
            name: product['name'],
            description: product['description'] ?? '',
            oldPrice: _parsePrice(product['old_price']),
            newPrice: _parsePrice(product['new_price']),
            categoryId: product['category_id'],
            isHot: product['is_hot'] == 1 || product['is_hot'] == true,
            imageUrl: product['image_url'] ?? '',
          ),
        );
      }
      return products;
    } catch (e) {
      throw Exception('Failed to fetch products by category: $e');
    }
  }

  // Fetch hot products
  static Future<List<Product>> fetchHotProducts() async {
    try {
      final response = await ApiClient.get('/products/hot/list');
      List<Product> products = [];
      for (var product in response) {
        products.add(
          Product(
            id: product['id'],
            name: product['name'],
            description: product['description'] ?? '',
            oldPrice: _parsePrice(product['old_price']),
            newPrice: _parsePrice(product['new_price']),
            categoryId: product['category_id'],
            isHot: product['is_hot'] == 1 || product['is_hot'] == true,
            imageUrl: product['image_url'] ?? '',
          ),
        );
      }
      return products;
    } catch (e) {
      throw Exception('Failed to fetch hot products: $e');
    }
  }

  // Fetch product by ID
  static Future<Product> fetchProductById(String productId) async {
    try {
      final response = await ApiClient.get('/products/$productId');
      return Product(
        id: response['id'],
        name: response['name'],
        description: response['description'] ?? '',
        oldPrice: _parsePrice(response['old_price']),
        newPrice: _parsePrice(response['new_price']),
        categoryId: response['category_id'],
        isHot: response['is_hot'] == 1 || response['is_hot'] == true,
        imageUrl: response['image_url'] ?? '',
      );
    } catch (e) {
      throw Exception('Failed to fetch product: $e');
    }
  }
}
