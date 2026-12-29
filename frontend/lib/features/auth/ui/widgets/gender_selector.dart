import 'package:flutter/material.dart';
import 'package:glow_skin/features/auth/ui/widgets/auth_text_field.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';

/// اختيار "النوع": زرارين (أنثى / ذكر). القيمة اللي بتروح للسيرفر:
/// 'female' أو 'male'. جزء من الـ Form عشان الـ validation.
class GenderSelector extends FormField<String> {
  GenderSelector({
    super.key,
    required String label,
    required String requiredMessage,
    required ValueChanged<String> onChanged,
  }) : super(
         validator: (v) => v == null ? requiredMessage : null,
         builder: (state) {
           final context = state.context;

           Widget chip(String value, String text, IconData icon) {
             return Expanded(
               child: _GenderChip(
                 text: text,
                 icon: icon,
                 selected: state.value == value,
                 hasError: state.hasError,
                 onTap: () {
                   state.didChange(value);
                   onChanged(value);
                 },
               ),
             );
           }

           return Column(
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
               AuthFieldLabel(label),
               const SizedBox(height: 6),
               Row(
                 children: [
                   chip('female', context.tr('female'), Icons.female),
                   const SizedBox(width: 10),
                   chip('male', context.tr('male'), Icons.male),
                 ],
               ),
               if (state.hasError)
                 Padding(
                   padding: const EdgeInsetsDirectional.only(top: 4, start: 4),
                   child: Text(
                     state.errorText!,
                     style: const TextStyle(
                       fontSize: 11,
                       color: AppColors.error,
                     ),
                   ),
                 ),
             ],
           );
         },
       );
}

class _GenderChip extends StatelessWidget {
  const _GenderChip({
    required this.text,
    required this.icon,
    required this.selected,
    required this.hasError,
    required this.onTap,
  });

  final String text;
  final IconData icon;
  final bool selected;
  final bool hasError;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.accentViolet : AppColors.fieldIcon;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 45,
        decoration: BoxDecoration(
          color: selected ? AppColors.chipSelectedBg : AppColors.surface,
          borderRadius: BorderRadius.circular(kAuthFieldRadius),
          border: Border.all(
            color: selected
                ? AppColors.brandPurple
                : (hasError ? AppColors.error : AppColors.fieldBorder),
            width: selected ? 1.6 : 1,
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 4),
              Text(
                text,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? AppColors.accentViolet : AppColors.hint,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
