import 'package:flutter/material.dart';
import 'package:glow_skin/features/auth/ui/widgets/auth_text_field.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';

/// حقل "تاريخ الميلاد": بيفتح date picker، وبيعرض التاريخ بلغة الأبلكيشن
/// (عربي: ١٥ مارس ١٩٩٨). جزء من الـ Form عشان الـ validation.
class BirthdateField extends FormField<DateTime> {
  BirthdateField({
    super.key,
    required String label,
    required String hint,
    required String requiredMessage,
    required ValueChanged<DateTime> onChanged,
  }) : super(
         validator: (v) => v == null ? requiredMessage : null,
         builder: (state) {
           final context = state.context;
           final value = state.value;

           Future<void> pick() async {
             final now = DateTime.now();
             final picked = await showDatePicker(
               context: context,
               initialDate: value ?? DateTime(now.year - 20, 1, 1),
               firstDate: DateTime(1920),
               lastDate: now,
             );
             if (picked == null) return;
             state.didChange(picked);
             onChanged(picked);
           }

           final text = value == null
               ? hint
               : context.digits(
                   MaterialLocalizations.of(context).formatMediumDate(value),
                 );

           return Column(
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
               AuthFieldLabel(label),
               const SizedBox(height: 6),
               GestureDetector(
                 onTap: pick,
                 behavior: HitTestBehavior.opaque,
                 child: AuthFieldBox(
                   hasError: state.hasError,
                   child: SizedBox(
                     height: 43,
                     child: Row(
                       children: [
                         const SizedBox(width: 14),
                         const Icon(
                           Icons.calendar_today_outlined,
                           size: 18,
                           color: AppColors.fieldIcon,
                         ),
                         const SizedBox(width: 10),
                         Expanded(
                           child: Text(
                             text,
                             maxLines: 1,
                             overflow: TextOverflow.ellipsis,
                             style: TextStyle(
                               fontSize: 15,
                               color: value == null
                                   ? AppColors.hint
                                   : AppColors.fieldText,
                             ),
                           ),
                         ),
                       ],
                     ),
                   ),
                 ),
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
