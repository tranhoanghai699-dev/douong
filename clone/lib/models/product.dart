class CategoryModel {
  final String id;
  final String name;
  final int count;

  CategoryModel({required this.id, required this.name, required this.count});
}

class Product {
  final String id;
  final String name;
  final String description;
  final double oldPrice;
  final double newPrice;
  final String categoryId;
  final bool isHot;
  final String imageUrl;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.oldPrice,
    required this.newPrice,
    required this.categoryId,
    this.isHot = false,
    required this.imageUrl,
  });
}
