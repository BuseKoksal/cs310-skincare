
class Product {
  final int id;
  final String name;
  final String brand;
  final String category;
  final String skinType;
  final String description;
  final String imageUrl;

  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.skinType,
    required this.description,
    required this.imageUrl,
  });

  // Convert JSON/Map data into a Product object
  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: int.tryParse(map['id']?.toString() ?? '') ?? 0,
      name: map['name']?.toString() ?? 'Unknown Product',
      brand: map['brand']?.toString() ?? 'Unknown Brand',
      category: map['category']?.toString() ?? 'Other',
      skinType: map['skinType']?.toString() ?? 'All',
      description: map['description']?.toString() ?? '',
      imageUrl: map['imageUrl']?.toString() ?? '',
    );
  }

  // Convert a Product object into a Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'brand': brand,
      'category': category,
      'skinType': skinType,
      'description': description,
      'imageUrl': imageUrl,
    };
  }
}
