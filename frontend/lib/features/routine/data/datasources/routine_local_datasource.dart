import 'package:glow_skin/features/routine/domain/entities/product.dart';

import '../../domain/entities/routine_step.dart';

class RoutineLocalDataSource {
  Product getProduct(String type) {
    switch (type) {
      case 'cleanser':
        return const Product(
          id: 'cleanser',
          name: 'Gentle Cleanser',
          stepLabel: 'STEP 1 · CLEANSE',
          price: 18,
          productType: 'cleanser',
          ingredients: [
            Ingredient(
              name: 'Salicylic Acid',
              description: 'Clears excess oil and blackheads',
            ),
            Ingredient(
              name: 'Niacinamide',
              description: 'Refines pores and evens texture',
            ),
            Ingredient(name: 'Glycerin', description: 'Keeps skin hydrated'),
          ],
        );
      case 'serum':
        return const Product(
          id: 'serum',
          name: 'Daily Care Serum',
          stepLabel: 'STEP 2 · TREAT',
          price: 28,
          productType: 'serum',
          ingredients: [
            Ingredient(
              name: 'Niacinamide',
              description: 'Balances oil and refines pores',
            ),
            Ingredient(
              name: 'Salicylic Acid',
              description: 'Clears pores and reduces breakouts',
            ),
            Ingredient(
              name: 'Zinc PCA',
              description: 'Helps control shine and calm skin',
            ),
            Ingredient(
              name: 'Glycerin',
              description: 'Attracts moisture to keep skin plump',
            ),
          ],
        );
      case 'cream':
        return const Product(
          id: 'cream',
          name: 'Restore Cream',
          stepLabel: 'STEP 3 · MOISTURIZE',
          price: 34,
          productType: 'cream',
          ingredients: [
            Ingredient(
              name: 'Ceramides',
              description: 'Restores the skin barrier',
            ),
            Ingredient(
              name: 'Hyaluronic Acid',
              description: 'Deep hydration for dry skin',
            ),
            Ingredient(
              name: 'Squalane',
              description: 'Lightweight, non-greasy moisture',
            ),
          ],
        );
      default:
        return getProduct('cleanser');
    }
  }

  Future<List<RoutineStep>> getRoutineSteps() async {
    return const [
      RoutineStep(
        stepLabel: 'STEP 1 · CLEANSE',
        title: 'Gentle Cleanser',
        description: 'Clears excess oil and blackheads',
        price: 18,
        productType: 'cleanser', // ← غيري imagePath
      ),
      RoutineStep(
        stepLabel: 'STEP 2 · TREAT',
        title: 'Daily Care Serum',
        description: 'Targets acne and dark spots',
        price: 28,
        productType: 'serum',
      ),
      RoutineStep(
        stepLabel: 'STEP 3 · MOISTURIZE',
        title: 'Restore Cream',
        description: 'Oil-free hydration for oily skin',
        price: 34,
        productType: 'cream',
      ),
    ];
  }
}
