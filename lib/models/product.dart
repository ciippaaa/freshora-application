import '../core/config/app_config.dart';
import '../core/utils/parsers.dart';

class Product {
  final int id;
  final String name;
  final String description;
  final double price;
  final int stock;
  final String? imageUrl;
  final int? categoryId;
  final String? categoryName;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    this.imageUrl,
    this.categoryId,
    this.categoryName,
  });

  factory Product.fromJson(Map<String, dynamic> j) {
    final cat = j['category'] ?? j['Category'];
    return Product(
      id: toInt(j['id']) ?? 0,
      name: (j['name'] ?? '').toString(),
      description: (j['description'] ?? '').toString(),
      price: toDouble(j['price']),
      stock: toInt(j['stock']) ?? 0,
      imageUrl: AppConfig.imageUrl(
          (j['image'] ?? j['image_url'] ?? j['imageUrl'] ?? j['photo'])
              ?.toString()),
      categoryId: toInt(j['category_id'] ?? (cat is Map ? cat['id'] : null)),
      categoryName:
          (j['category_name'] ?? (cat is Map ? cat['name'] : null))?.toString(),
    );
  }
}
