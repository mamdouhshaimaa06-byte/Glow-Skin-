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
  final int totalIngredients;

  /// تحذير الاستخدام بلغة التطبيق (null = مفيش)
  final String? warning;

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
    this.totalIngredients = 0,
    this.warning,
  });

  // ============ 👇 Getter مضافة عشان product_details_page ============

  /// نوع المنتج (serum / cream / cleanser) — مشتقة من category
  String get productType {
    final c = category?.toLowerCase();
    if (c == null || c.isEmpty) return 'cleanser';
    if (c.contains('serum')) return 'serum';
    if (c.contains('cream') || c.contains('moistur')) return 'cream';
    if (c.contains('cleanser') || c.contains('wash')) return 'cleanser';
    return c;
  }

  /// label الخطوة (Cleanser / Treatment / Moisturizer / Protect)
  String get stepLabel {
    if (step != null && step!.isNotEmpty) return step!;
    switch (productType) {
      case 'serum':
        return 'Treatment';
      case 'cream':
        return 'Moisturizer';
      case 'cleanser':
      default:
        return 'Cleanser';
    }
  }

  // ============ 👆 نهاية الـ getters ============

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
      totalIngredients: json['totalIngredients'] ?? 0,
      warning: json['warning'],
    );
  }
}
