import 'package:flutter/material.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/shared/widgets/app_scaffold.dart';

import 'package:glow_skin/features/profile/logic/models/questionnaire_answers.dart';
import 'package:glow_skin/features/profile/ui/quick_questions/widgets/step_header.dart';
import 'package:glow_skin/features/profile/ui/quick_questions/steps/allergies_step.dart';
import 'package:glow_skin/features/profile/ui/quick_questions/steps/goal_step.dart';
import 'package:glow_skin/features/profile/ui/quick_questions/steps/products_step.dart';
import 'package:glow_skin/features/profile/ui/quick_questions/steps/summary_step.dart';

/// الأربع خطوات: الهدف ← الحساسية ← المنتجات الحالية ← الملخص.
class QuestionsFlowScreen extends StatefulWidget {
  const QuestionsFlowScreen({
    super.key,
    required this.skinType,
    required this.concerns,
    this.onFinish,
    this.onSkip,
  });

  final String skinType;
  final List<String> concerns;
  final ValueChanged<QuestionnaireAnswers>? onFinish;
  final VoidCallback? onSkip;

  @override
  State<QuestionsFlowScreen> createState() => _QuestionsFlowScreenState();
}

class _QuestionsFlowScreenState extends State<QuestionsFlowScreen> {
  static const _totalSteps = 4;
  static const _summaryStep = _totalSteps - 1;

  final _otherAllergy = TextEditingController();
  final Set<String> _allergies = {};
  final Set<String> _products = {};
  String _goal = QuestionnaireOptions.goals.first;

  int _step = 0;

  /// true لما تكون راجعة تعدّل إجابة من صفحة الملخص.
  bool _editing = false;

  bool get _hasAllergyAnswer =>
      _allergies.isNotEmpty || _otherAllergy.text.trim().isNotEmpty;

  @override
  void dispose() {
    _otherAllergy.dispose();
    super.dispose();
  }

  void _goTo(int step, {bool editing = false}) {
    FocusScope.of(context).unfocus();
    setState(() {
      _step = step;
      _editing = editing;
    });
  }

  void _next() => _goTo(_editing ? _summaryStep : _step + 1);

  void _back() => _goTo(_editing ? _summaryStep : _step - 1);

  /// "لا يوجد" بيلغي باقي الاختيارات، وأي اختيار تاني بيلغي "لا يوجد".
  void _toggle(Set<String> selected, String key, String noneKey) {
    setState(() {
      if (selected.remove(key)) return;
      if (key == noneKey) {
        selected.clear();
      } else {
        selected.remove(noneKey);
      }
      selected.add(key);
    });
  }

  void _toggleAllergy(String key) {
    const none = QuestionnaireOptions.noAllergy;
    if (key == none && !_allergies.contains(none)) _otherAllergy.clear();
    _toggle(_allergies, key, none);
  }

  void _onOtherAllergyChanged(String text) {
    setState(() {
      if (text.trim().isNotEmpty) {
        _allergies.remove(QuestionnaireOptions.noAllergy);
      }
    });
  }

  QuestionnaireAnswers get _answers => QuestionnaireAnswers(
    goal: _goal,
    allergies: Set.unmodifiable(_allergies),
    otherAllergy: _otherAllergy.text.trim(),
    products: Set.unmodifiable(_products),
  );

  Widget _buildStep() {
    return switch (_step) {
      0 => GoalStep(
        selected: _goal,
        onSelect: (goal) => setState(() => _goal = goal),
        onNext: _next,
      ),
      1 => AllergiesStep(
        selected: _allergies,
        otherController: _otherAllergy,
        onToggle: _toggleAllergy,
        onOtherChanged: _onOtherAllergyChanged,
        onNext: _hasAllergyAnswer ? _next : null,
      ),
      2 => ProductsStep(
        selected: _products,
        onToggle: (key) =>
            _toggle(_products, key, QuestionnaireOptions.noProduct),
        onNext: _products.isNotEmpty ? _next : null,
      ),
      _ => SummaryStep(
        answers: _answers,
        onEdit: (step) => _goTo(step, editing: true),
        onFinish: _hasAllergyAnswer && _products.isNotEmpty
            ? () => widget.onFinish?.call(_answers)
            : null,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    // زرار الرجوع بتاع الموبايل بيرجّع خطوة بدل ما يقفل الصفحة
    return PopScope(
      canPop: _step == 0 && !_editing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: AppScaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 14, 28, 0),
                child: StepHeader(
                  currentStep: _step + 1,
                  totalSteps: _totalSteps,
                  backLabel: context.tr('back'),
                  onBack: () => Navigator.of(context).maybePop(),
                  // 👈 شلنا skipLabel و onSkip
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: KeyedSubtree(
                    key: ValueKey(_step),
                    child: _buildStep(),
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
