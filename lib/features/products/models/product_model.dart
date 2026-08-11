class ProductModel {
  final String? id;
  final String name;
  final String description;
  final double price;
  final double? discount;
  final int? stock;
  final String category;
  final String thumbnail;
  final String material;
  bool isFavorite;

  ProductModel({
    this.id,
    required this.name,
    required this.description,
    required this.price,
    this.discount,
    this.stock,
    required this.category,
    required this.thumbnail,
    this.isFavorite = false,
    required this.material,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id']?.toString(),
      name: json['name']?.toString() ?? 'Product',
      description: json['description']?.toString() ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      discount: (json['discount'] as num?)?.toDouble() ?? 0.0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      category: json['category']?.toString() ?? 'unknown',
      thumbnail: json['thumbnail']?.toString() ?? '',
      isFavorite: json['isFavorite'] ?? false,
      material: json['material']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "description": description,
      "price": price,
      "discount": discount,
      "stock": stock,
      "category": category,
      "thumbnail": thumbnail,
      "isFavorite": isFavorite,
    };
  }
}
