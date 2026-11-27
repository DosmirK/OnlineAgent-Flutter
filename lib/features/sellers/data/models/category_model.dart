import '../../domain/entities/category.dart';

class CategoryModel {
  final int id;
  final int sellerId;
  final String name;

  const CategoryModel({
    required this.id,
    required this.sellerId,
    required this.name,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: (json['id'] as num).toInt(),
      sellerId: (json['seller_id'] as num).toInt(),
      name: json['name'] as String,
    );
  }

  Category toEntity() {
    return Category(id: id, sellerId: sellerId, name: name);
  }
}
