class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.rating,
    required this.thumbnail,
    required this.images,
    required this.stock,
    this.brand,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'] as int,
    title: json['title'] as String,
    description: json['description'] as String,
    category: json['category'] as String,
    price: (json['price'] as num).toDouble(),
    rating: (json['rating'] as num).toDouble(),
    thumbnail: json['thumbnail'] as String,
    images: List<String>.from(json['images'] as List? ?? const []),
    stock: json['stock'] as int,
    brand: json['brand'] as String?,
  );

  final int id;
  final String title, description, category, thumbnail;
  final double price, rating;
  final List<String> images;
  final int stock;
  final String? brand;

  String get formattedPrice => '\$${price.toStringAsFixed(2)}';
  String get categoryLabel => category.replaceAll('-', ' ');
}
