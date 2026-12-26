import 'package:flutter/material.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';

import 'package:glow_skin/features/profile/logic/models/questionnaire_answers.dart';
import 'package:glow_skin/features/profile/ui/quick_questions/widgets/option_card.dart';
import 'package:glow_skin/features/profile/ui/quick_questions/widgets/step_layout.dart';

class ProductsStep extends StatelessWidget {
  const ProductsStep({
    super.key,
    required this.selected,
    required this.onToggle,
    required this.onNext,
  });

  final Set<String> selected;
  final ValueChanged<String> onToggle;

  /// null = لسه مفيش إجابة، فالزرار معطّل.
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    const none = QuestionnaireOptions.noProduct;

    return StepLayout(
      title: context.tr('products_title'),
      subtitle: context.tr('products_subtitle'),
      buttonLabel: context.tr('next'),
      onPressed: onNext,
      children: [
        for (final product in QuestionnaireOptions.products)
          OptionCard(
            title: context.tr(product),
            subtitle: context.tr('${product}_sub'),
            selected: selected.contains(product),
            onTap: () => onToggle(product),
          ),
        OptionCard(
          title: context.tr(none),
          selected: selected.contains(none),
          onTap: () => onToggle(none),
        ),
      ],
    );
  }
}
