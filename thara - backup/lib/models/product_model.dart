/// Model for inventory products.
import 'package:thara/models/inventory_model.dart';

class Product {
  final String id;
  final String name;
  final int stock;
  final String category;
  final bool isMasterData;

  Product({
    required this.id,
    required this.name,
    required this.stock,
    required this.category,
    this.isMasterData = false,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      stock: json['stock'] ?? 0,
      category: json['category'] ?? 'other',
    );
  }

  factory Product.fromInventoryItem(InventoryItem item) {
    return Product(
      id: item.id?.toString() ?? '',
      name: item.productName,
      stock: item.quantity,
      category: item.productType,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'stock': stock,
      'category': category,
    };
  }



  Product copyWith({
    String? id,
    String? name,
    int? stock,
    String? category,
    bool? isMasterData,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      stock: stock ?? this.stock,
      category: category ?? this.category,
      isMasterData: isMasterData ?? this.isMasterData,
    );
  }
  /// Sample data for demonstration
  static List<Product> getSampleData() {
    return [
      Product(id: '1', name: 'HFX Strw', stock: 5, category: 'straw'),
      Product(id: '2', name: 'HFX Strw', stock: 5, category: 'straw'),
      Product(id: '3', name: 'Vitamin Mix', stock: 10, category: 'medicine'),
      Product(id: '4', name: 'AI Gun', stock: 3, category: 'semen'),
    ];
  }

  /// Get all unique categories from a list of products
  static List<String> getCategories(List<Product> products) {
    final categories = products.map((p) => p.category).toSet().toList();
    categories.sort();
    return categories;
  }
}
