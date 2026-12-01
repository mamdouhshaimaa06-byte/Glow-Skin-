/// القيم هنا هي نفسها مفاتيح الترجمة، وترتيبها = ترتيب ظهورها في الصفحة.
abstract final class QuestionnaireOptions {
  static const goals = [
    'goal_acne',
    'goal_even_tone',
    'goal_wrinkles',
    'goal_shine',
    'goal_hydration',
  ];

  static const noAllergy = 'allergy_none';
  static const allergies = [
    'q_allergy_fragrance',
    'allergy_alcohol',
    'q_allergy_salicylic',
    'q_allergy_retinol',
    'allergy_vitamin_c',
    'allergy_aha',
    'allergy_sulfates',
    'allergy_parabens',
    'allergy_essential_oils',
  ];

  static const noProduct = 'product_none';
  static const products = [
    'product_cleanser',
    'product_serum',
    'product_moisturizer',
    'product_sunscreen',
  ];
}

/// إجابات المستخدمة اللي بترجع في آخر الـ flow.
class QuestionnaireAnswers {
  const QuestionnaireAnswers({
    required this.goal,
    required this.allergies,
    required this.otherAllergy,
    required this.products,
  });

  final String goal;
  final Set<String> allergies;
  final String otherAllergy;
  final Set<String> products;
}
