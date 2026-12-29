import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';

/// ستايل حقول صفحات الـ Auth (Figma): أبيض، حدود رفيعة، زوايا 16.
/// لما الحقل يتعمله focus الحدود بتبقى gradient.
const double kAuthFieldRadius = 16;

/// العنوان اللي فوق أي حقل (الاسم الكامل، البريد...).
class AuthFieldLabel extends StatelessWidget {
  const AuthFieldLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AppColors.labelPurple,
      ),
    );
  }
}

/// البرواز المشترك لكل الحقول (نص، تاريخ، ...) عشان يبقوا نفس الشكل بالظبط.
class AuthFieldBox extends StatelessWidget {
  const AuthFieldBox({
    super.key,
    required this.child,
    this.focused = false,
    this.hasError = false,
  });

  final Widget child;
  final bool focused;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final borderWidth = focused ? 1.6 : 1.0;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: EdgeInsets.all(borderWidth),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(kAuthFieldRadius),
        gradient: focused ? AppColors.primaryGradient : null,
        color: focused
            ? null
            : (hasError ? AppColors.error : AppColors.fieldBorder),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(kAuthFieldRadius - borderWidth),
        child: ColoredBox(color: AppColors.surface, child: child),
      ),
    );
  }
}

class AuthTextField extends StatefulWidget {
  final String label;
  final String? hintText;
  final IconData icon;
  final TextEditingController controller;
  final bool isPassword;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;

  const AuthTextField({
    super.key,
    required this.label,
    this.hintText,
    required this.icon,
    required this.controller,
    this.isPassword = false,
    this.keyboardType = TextInputType.text,
    this.validator,
  });

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  final _focus = FocusNode();
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final focused = _focus.hasFocus;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AuthFieldLabel(widget.label),
        const SizedBox(height: 6),
        AuthFieldBox(
          focused: focused,
          child: TextFormField(
            controller: widget.controller,
            focusNode: _focus,
            keyboardType: widget.keyboardType,
            obscureText: widget.isPassword && _obscure,
            obscuringCharacter: '●',
            validator: widget.validator,
            style: TextStyle(
              fontSize: widget.isPassword && _obscure ? 13 : 15,
              letterSpacing: widget.isPassword && _obscure ? 2 : 0,
              color: widget.isPassword && _obscure
                  ? AppColors.titleDark
                  : AppColors.fieldText,
            ),
            decoration: InputDecoration(
              isDense: true,
              filled: false,
              contentPadding: const EdgeInsets.symmetric(vertical: 13),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              hintText: widget.hintText,
              hintStyle: const TextStyle(
                fontSize: 15,
                letterSpacing: 0,
                color: AppColors.hint,
              ),
              prefixIcon: Icon(
                widget.icon,
                size: 20,
                color: AppColors.fieldIcon,
              ),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 48,
                minHeight: 20,
              ),
              suffixIcon: widget.isPassword
                  ? IconButton(
                      icon: Icon(
                        // العين بتوضح الحالة: مقفولة = الباسورد مخفي، مفتوحة = ظاهر
                        _obscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 20,
                        color: AppColors.fieldIcon,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    )
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}
