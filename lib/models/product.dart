class Product {
  final String id;
  final String name;
  final String brand;
  final String category;
  final String imageUrl;
  final String description;
  final List<String> ingredients;
  final List<String> suitableFor;

  Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.imageUrl,
    required this.description,
    this.ingredients = const [],
    this.suitableFor = const [],
  });
}