class Ingredient {
  final String name;
  final String description;
  const Ingredient({required this.name, required this.description});
}

class Product {
  final String id;
  final String name;
  final String stepLabel;
  final double price;
  final String productType;
  final List<Ingredient> ingredients;

  const Product({
    required this.id,
    required this.name,
    required this.stepLabel,
    required this.price,
    required this.productType,
    required this.ingredients,
  });
}
