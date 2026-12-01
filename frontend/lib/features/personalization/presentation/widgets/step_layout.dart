import 'package:flutter/material.dart';
import 'package:glow_skin/core/constants/app_colors.dart';
import 'package:glow_skin/core/widgets/gradient_button.dart';

/// الشكل المشترك لكل خطوة: عنوان + محتوى بيعمل scroll + زرار ثابت تحت.
class StepLayout extends StatelessWidget {
  const StepLayout({
    super.key,
    required this.title,
    required this.children,
    required this.buttonLabel,
    required this.onPressed,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final String buttonLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Expanded(
          child: ListView(
            primary: false,
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              Text(
                title,
                style: textTheme.headlineMedium?.copyWith(
                  fontSize: 25,
                  height: 1.4,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 8),
                Text(
                  subtitle!,
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 13.5,
                    color: AppColors.homeSlate,
                  ),
                ),
              ],
              const SizedBox(height: 22),
              ...children,
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 0, 28, 16),
          child: GradientButton(label: buttonLabel, onPressed: onPressed),
        ),
      ],
    );
  }
}
