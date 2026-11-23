class RoutineStep {
  final String stepLabel;
  final String title;
  final String description;
  final double price;
  final String productType; // ← 'cleanser' / 'serum' / 'cream'
  final bool isCompleted;

  const RoutineStep({
    required this.stepLabel,
    required this.title,
    required this.description,
    required this.price,
    required this.productType,
    this.isCompleted = false,
  });

  RoutineStep copyWith({bool? isCompleted}) {
    return RoutineStep(
      stepLabel: stepLabel,
      title: title,
      description: description,
      price: price,
      productType: productType,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
