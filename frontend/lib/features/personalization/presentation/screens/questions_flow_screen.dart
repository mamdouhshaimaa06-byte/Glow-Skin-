import 'package:flutter/material.dart';

/// GlowySkin quick questions wizard (UI/UX only, no API calls).
/// Usage:
///   Navigator.push(context, MaterialPageRoute(
///     builder: (_) => QuestionsFlowScreen(
///       onFinish: (answers) { /* later: send answers to your API */ },
///       onSkip: () { /* go to Home */ },
///     ),
///   ));

class _C {
  static const purple = Color(0xFF8B4CEF);
  static const pink = Color(0xFFED4880);
  static const ink = Color(0xFF1A0D2E);
  static const muted = Color(0xFF5E4B7A);
  static const track = Color(0xFFE3D6F3);
  static const border = Color(0xFFDCC4F6);
  static const glass = Color(0xD9F9F3FA);
  static const link = Color(0xFF6A33C9);
  static const gradient = LinearGradient(colors: [purple, pink]);
}

class QuestionsAnswers {
  String? age;
  final Set<String> concerns = {};
  final Set<String> allergies = {};
}

class _Question {
  final String title;
  final String subtitle;
  final List<String> options;
  final bool multi;
  final int maxSelect; // only used when multi == true
  final String? exclusive; // option that clears the others (e.g. "None")

  const _Question({
    required this.title,
    required this.subtitle,
    required this.options,
    this.multi = false,
    this.maxSelect = 99,
    this.exclusive,
  });
}

const _questions = [
  _Question(
    title: 'How old are you?',
    subtitle: 'Skin changes with age, so this helps us tune your analysis.',
    options: ['18–24', '25–34', '35–44', '45+'],
  ),
  _Question(
    title: 'What bothers your skin most?',
    subtitle: 'Pick up to 3 and the AI will focus on them.',
    options: [
      'Acne',
      'Wrinkles',
      'Dark spots',
      'Dryness',
      'Oiliness',
      'Sensitivity',
    ],
    multi: true,
    maxSelect: 3,
  ),
  _Question(
    title: 'Any ingredient allergies?',
    subtitle: 'We will keep them out of your recommendations.',
    options: ['Retinol', 'Fragrance', 'Salicylic Acid', 'None'],
    multi: true,
    exclusive: 'None',
  ),
];

class QuestionsFlowScreen extends StatefulWidget {
  final void Function(QuestionsAnswers answers) onFinish;
  final VoidCallback onSkip;

  const QuestionsFlowScreen({
    super.key,
    required this.onFinish,
    required this.onSkip,
  });

  @override
  State<QuestionsFlowScreen> createState() => _QuestionsFlowScreenState();
}

class _QuestionsFlowScreenState extends State<QuestionsFlowScreen> {
  final _controller = PageController();
  final _answers = QuestionsAnswers();
  int _step = 0;

  bool get _isLast => _step == _questions.length - 1;

  Set<String> _selectedFor(int i) {
    switch (i) {
      case 0:
        return _answers.age == null ? <String>{} : {_answers.age!};
      case 1:
        return _answers.concerns;
      default:
        return _answers.allergies;
    }
  }

  void _toggle(int i, String option) {
    final q = _questions[i];
    setState(() {
      if (!q.multi) {
        _answers.age = option;
        return;
      }
      final set = i == 1 ? _answers.concerns : _answers.allergies;
      if (set.contains(option)) {
        set.remove(option);
      } else {
        if (q.exclusive != null) {
          if (option == q.exclusive) {
            set.clear();
          } else {
            set.remove(q.exclusive);
          }
        }
        if (set.length < q.maxSelect) set.add(option);
      }
    });
  }

  Future<void> _goTo(int page) async {
    setState(() => _step = page);
    await _controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  void _next() {
    if (_isLast) {
      widget.onFinish(_answers);
    } else {
      _goTo(_step + 1);
    }
  }

  void _back() {
    if (_step == 0) {
      Navigator.maybePop(context);
    } else {
      _goTo(_step - 1);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const _Background(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, // 👈 ضيفي ده

                children: [
                  const Padding(
                    padding: EdgeInsets.only(bottom: 20),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'Glow',
                            style: TextStyle(color: Color(0xFFF2557F)),
                          ),
                          TextSpan(
                            text: 'Skin',
                            style: TextStyle(color: Color(0xFF8B4DFF)),
                          ),
                        ],
                      ),
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _TopBar(
                    step: _step,
                    total: _questions.length,
                    onBack: _back,
                    onSkip: widget.onSkip,
                  ),
                  const SizedBox(height: 16),
                  _ProgressBar(step: _step, total: _questions.length),
                  const SizedBox(height: 32),
                  Expanded(
                    child: PageView.builder(
                      controller: _controller,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _questions.length,
                      itemBuilder: (_, i) => _QuestionPage(
                        question: _questions[i],
                        selected: _selectedFor(i),
                        onTap: (o) => _toggle(i, o),
                      ),
                    ),
                  ),
                  _PrimaryButton(
                    label: _isLast ? 'Finish' : 'Next',
                    onPressed: _next,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Background extends StatelessWidget {
  const _Background();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFE7D6F8), Color(0xFFFCEFFF), Color(0xFFF8E2EE)],
              stops: [0, .45, 1],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(-.76, -.88),
              radius: .9,
              colors: [const Color(0xFFDCC4F6), const Color(0x00DCC4F6)],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(.9, .56),
              radius: .9,
              colors: [const Color(0xFFF5CEE5), const Color(0x00F5CEE5)],
            ),
          ),
        ),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  final int step;
  final int total;
  final VoidCallback onBack;
  final VoidCallback onSkip;

  const _TopBar({
    required this.step,
    required this.total,
    required this.onBack,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Semantics(
            button: true,
            label: 'Back',
            child: GestureDetector(
              onTap: onBack,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _C.glass,
                  border: Border.all(color: Colors.white),
                ),
                child: const Icon(
                  Icons.chevron_left_rounded,
                  color: _C.ink,
                  size: 26,
                ),
              ),
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Text(
              'Step ${step + 1} of $total',
              key: ValueKey(step),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _C.muted,
              ),
            ),
          ),
          TextButton(
            onPressed: onSkip,
            style: TextButton.styleFrom(
              foregroundColor: _C.link,
              minimumSize: const Size(44, 44),
              padding: const EdgeInsets.symmetric(horizontal: 4),
            ),
            child: const Text(
              'Skip',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final int step;
  final int total;

  const _ProgressBar({required this.step, required this.total});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(total, (i) {
        final active = i <= step;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i == total - 1 ? 0 : 8),
            child: Container(
              height: 6,
              decoration: BoxDecoration(
                color: _C.track,
                borderRadius: BorderRadius.circular(6),
              ),
              child: AnimatedFractionallySizedBox(
                duration: const Duration(milliseconds: 380),
                curve: Curves.easeOutCubic,
                alignment: Alignment.centerLeft,
                widthFactor: active ? 1 : 0,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: _C.gradient,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _QuestionPage extends StatelessWidget {
  final _Question question;
  final Set<String> selected;
  final void Function(String option) onTap;

  const _QuestionPage({
    required this.question,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question.title,
            style: const TextStyle(
              fontSize: 30,
              height: 1.15,
              fontWeight: FontWeight.w700,
              color: _C.ink,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            question.subtitle,
            style: const TextStyle(fontSize: 15, height: 1.45, color: _C.muted),
          ),
          const SizedBox(height: 32),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final o in question.options)
                _OptionChip(
                  label: o,
                  selected: selected.contains(o),
                  onTap: () => onTap(o),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OptionChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _OptionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            gradient: selected ? _C.gradient : null,
            color: selected ? null : _C.glass,
            borderRadius: BorderRadius.circular(24),
            border: selected ? null : Border.all(color: _C.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                const Icon(Icons.check_rounded, color: Colors.white, size: 18),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? Colors.white : _C.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _PrimaryButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: double.infinity,
        height: 56,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: _C.gradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Color(0x4DED4880),
              blurRadius: 24,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Text(
            label,
            key: ValueKey(label),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
