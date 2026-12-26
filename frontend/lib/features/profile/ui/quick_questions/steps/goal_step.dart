import 'package:flutter/material.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';

import 'package:glow_skin/features/profile/logic/models/questionnaire_answers.dart';
import 'package:glow_skin/features/profile/ui/quick_questions/widgets/option_card.dart';
import 'package:glow_skin/features/profile/ui/quick_questions/widgets/step_layout.dart';

class GoalStep extends StatelessWidget {
  const GoalStep({
    super.key,
    required this.selected,
    required this.onSelect,
    required this.onNext,
  });

  final String selected;
  final ValueChanged<String> onSelect;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return StepLayout(
      title: context.tr('goal_title'),
      subtitle: context.tr('goal_subtitle'),
      buttonLabel: context.tr('next'),
      onPressed: onNext,
      children: [
        for (final goal in QuestionnaireOptions.goals)
          OptionCard(
            title: context.tr(goal),
            subtitle: context.tr('${goal}_sub'),
            selected: selected == goal,
            onTap: () => onSelect(goal),
          ),
      ],
    );
  }
}
