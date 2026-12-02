class Ingredient {
  final int id;
  final String name;
  final String nameEn;
  final String? benefit;
  final String? benefitEn;

  const Ingredient({
    required this.id,
    required this.name,
    required this.nameEn,
    this.benefit,
    this.benefitEn,
  });

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      nameEn: json['nameEn'] ?? '',
      benefit: json['benefit'],
      benefitEn: json['benefitEn'],
    );
  }
}

class Product {
  final int id;
  final String name;
  final String? nameEn;
  final String? brand;
  final String? description;
  final String? descriptionEn;
  final double price;
  final String? imageUrl;
  final String? category;
  final String? step;
  final String? useTime;
  final List<String> concerns;
  final List<String> skinTypes;
  final List<Ingredient> ingredients;

  const Product({
    required this.id,
    required this.name,
    this.nameEn,
    this.brand,
    this.description,
    this.descriptionEn,
    required this.price,
    this.imageUrl,
    this.category,
    this.step,
    this.useTime,
    this.concerns = const [],
    this.skinTypes = const [],
    this.ingredients = const [],
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      nameEn: json['nameEn'],
      brand: json['brand'],
      description: json['description'],
      descriptionEn: json['descriptionEn'],
      price: (json['price'] ?? 0).toDouble(),
      imageUrl: json['imageUrl'],
      category: json['category'],
      step: json['step'],
      useTime: json['useTime'],
      concerns: (json['concerns'] as List?)?.cast<String>() ?? [],
      skinTypes: (json['skinTypes'] as List?)?.cast<String>() ?? [],
      ingredients:
          (json['ingredients'] as List?)
              ?.map((i) => Ingredient.fromJson(i))
              .toList() ??
          [],
    );
  }
}
