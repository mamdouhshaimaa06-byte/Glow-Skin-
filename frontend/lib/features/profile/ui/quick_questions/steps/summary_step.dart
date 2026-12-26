import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';

import 'package:glow_skin/features/profile/logic/models/questionnaire_answers.dart';
import 'package:glow_skin/features/profile/ui/quick_questions/widgets/gradient_border_box.dart';
import 'package:glow_skin/features/profile/ui/quick_questions/widgets/step_layout.dart';

class SummaryStep extends StatelessWidget {
  const SummaryStep({
    super.key,
    required this.answers,
    required this.onEdit,
    required this.onFinish,
  });

  final QuestionnaireAnswers answers;

  /// بيستقبل رقم الخطوة (من 0).
  final ValueChanged<int> onEdit;
  final VoidCallback? onFinish;

  @override
  Widget build(BuildContext context) {
    final separator = context.tr('list_separator');

    String join(Iterable<String> values) =>
        values.isEmpty ? '—' : values.join(separator);

    final allergies = join([
      for (final key in [
        QuestionnaireOptions.noAllergy,
        ...QuestionnaireOptions.allergies,
      ])
        if (answers.allergies.contains(key)) context.tr(key),
      if (answers.otherAllergy.isNotEmpty) answers.otherAllergy,
    ]);

    final products = join([
      for (final key in [
        QuestionnaireOptions.noProduct,
        ...QuestionnaireOptions.products,
      ])
        if (answers.products.contains(key)) context.tr(key),
    ]);

    return StepLayout(
      title: context.tr('summary_title'),
      subtitle: context.tr('summary_subtitle'),
      buttonLabel: context.tr('summary_build'),
      onPressed: onFinish,
      children: [
        _SummaryCard(
          label: context.tr('summary_goal'),
          value: context.tr(answers.goal),
          onEdit: () => onEdit(0),
        ),
        _SummaryCard(
          label: context.tr('summary_allergies'),
          value: allergies,
          onEdit: () => onEdit(1),
        ),
        _SummaryCard(
          label: context.tr('summary_products'),
          value: products,
          onEdit: () => onEdit(2),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.onEdit,
  });

  final String label;
  final String value;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
      child: GradientBorderBox(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(15, 12, 6, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 12.5,
                        color: AppColors.homeSlate,
                      ),
                    ),
                    Text(
                      value,
                      style: textTheme.titleLarge?.copyWith(
                        fontSize: 16,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onEdit,
                child: Text(
                  context.tr('summary_edit'),
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.brandPurple,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
