import '../core/utils/parsers.dart';

class Category {
  final int id;
  final String name;
  Category({required this.id, required this.name});

  factory Category.fromJson(Map<String, dynamic> j) =>
      Category(id: toInt(j['id']) ?? 0, name: (j['name'] ?? '').toString());
}
