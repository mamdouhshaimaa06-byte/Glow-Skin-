import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';

import 'package:glow_skin/features/profile/logic/models/questionnaire_answers.dart';
import 'package:glow_skin/features/profile/ui/quick_questions/widgets/allergy_chip.dart';
import 'package:glow_skin/features/profile/ui/quick_questions/widgets/gradient_border_box.dart';
import 'package:glow_skin/features/profile/ui/quick_questions/widgets/option_card.dart';
import 'package:glow_skin/features/profile/ui/quick_questions/widgets/step_layout.dart';

class AllergiesStep extends StatelessWidget {
  const AllergiesStep({
    super.key,
    required this.selected,
    required this.otherController,
    required this.onToggle,
    required this.onOtherChanged,
    required this.onNext,
  });

  final Set<String> selected;
  final TextEditingController otherController;
  final ValueChanged<String> onToggle;
  final ValueChanged<String> onOtherChanged;

  /// null = لسه مفيش إجابة، فالزرار معطّل.
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    const none = QuestionnaireOptions.noAllergy;

    return StepLayout(
      title: context.tr('allergy_title'),
      buttonLabel: context.tr('next'),
      onPressed: onNext,
      children: [
        OptionCard(
          title: context.tr(none),
          selected: selected.contains(none),
          onTap: () => onToggle(none),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 10,
                children: [
                  for (final allergy in QuestionnaireOptions.allergies)
                    AllergyChip(
                      label: context.tr(allergy),
                      selected: selected.contains(allergy),
                      onTap: () => onToggle(allergy),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              GradientBorderBox(
                radius: 18,
                borderGradient: AppColors.primaryGradient,
                child: TextField(
                  controller: otherController,
                  onChanged: onOtherChanged,
                  textInputAction: TextInputAction.done,
                  style: textTheme.bodyMedium,
                  decoration: InputDecoration(
                    hintText: context.tr('allergy_other_hint'),
                    hintStyle: textTheme.bodyMedium?.copyWith(
                      color: AppColors.hint,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Text(
                context.tr('allergy_disclaimer'),
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 12,
                  height: 1.7,
                  color: AppColors.homeSlate,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
