import 'package:glow_skin/features/product/logic/models/product.dart';

class RoutineStep {
  final int id;
  final int routineId;
  final int productId;
  final String stepType; // 'cleanse', 'treat', 'moisturize', 'protect'
  final String stepLabel;
  final int order;
  final bool completed;
  final Product product;

  const RoutineStep({
    required this.id,
    required this.routineId,
    required this.productId,
    required this.stepType,
    required this.stepLabel,
    required this.order,
    required this.completed,
    required this.product,
  });

  factory RoutineStep.fromJson(Map<String, dynamic> json) {
    return RoutineStep(
      id: json['id'] ?? 0,
      routineId: json['routineId'] ?? 0,
      productId: json['productId'] ?? 0,
      stepType: json['stepType'] ?? '',
      stepLabel: json['stepLabel'] ?? '',
      order: json['order'] ?? 0,
      completed: json['completed'] ?? false,
      product: Product.fromJson(json['product'] ?? {}),
    );
  }

  RoutineStep copyWith({bool? completed}) {
    return RoutineStep(
      id: id,
      routineId: routineId,
      productId: productId,
      stepType: stepType,
      stepLabel: stepLabel,
      order: order,
      completed: completed ?? this.completed,
      product: product,
    );
  }
}
