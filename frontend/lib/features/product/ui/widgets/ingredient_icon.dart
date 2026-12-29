import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';
import 'package:glow_skin/features/product/logic/models/product.dart';

class IngredientIcon extends StatelessWidget {
  const IngredientIcon({
    super.key,
    required this.ingredient,
    this.highlighted = false,
  });

  final Ingredient ingredient;

  /// المكوّن اللي عليه تحذير: الصندوق أبيض بدل البنفسجي الفاتح
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    const fallback = Icon(
      Icons.science_outlined,
      size: 24,
      color: AppColors.accentViolet,
    );

    return Container(
      width: 46,
      height: 46,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: highlighted ? Colors.white : AppColors.ingredientIconBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ingredient.id <= 0
          ? fallback
          : Image.asset(
              // الصورة مقصوصة بنفس مقاس مربع اللوحة، فبتملا الصندوق كله
              'assets/images/ingredients/${ingredient.id}.png',
              width: 46,
              height: 46,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => fallback,
            ),
    );
  }
}
