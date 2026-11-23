import 'package:flutter/material.dart';
import 'package:glow_skin/core/constants/app_colors.dart';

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
        Text(
          widget.label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.labelPurple,
          ),
        ),
        const SizedBox(height: 8),

        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(1.5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: focused ? AppColors.primaryGradient : null,
            color: focused ? null : AppColors.socialBtnBorder,
            boxShadow: [
              BoxShadow(
                color: AppColors.brandPurple.withValues(
                  alpha: focused ? 0.16 : 0.08,
                ),
                blurRadius: focused ? 20 : 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18.5),
            child: Container(
              decoration: focused
                  ? const BoxDecoration(color: AppColors.surface)
                  : const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.socialBtnBg1, // 👈 رجعنا اللون الأصلي
                          AppColors.socialBtnBg2, // 👈 رجعنا اللون الأصلي
                        ],
                      ),
                    ),
              child: TextFormField(
                controller: widget.controller,
                focusNode: _focus,
                keyboardType: widget.keyboardType,
                obscureText: widget.isPassword && _obscure,
                validator: widget.validator,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.titleDark,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  filled: false,
                  fillColor: Colors.transparent,
                  contentPadding: const EdgeInsets.symmetric(vertical: 15),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,

                  hintText: widget.hintText,
                  hintStyle: const TextStyle(
                    fontSize: 14,
                    color: AppColors.hint,
                  ),

                  prefixIcon: Icon(
                    widget.icon,
                    size: 20,
                    color: focused ? AppColors.accentMauve : AppColors.hint,
                  ),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 20,
                  ),
                  suffixIcon: widget.isPassword
                      ? IconButton(
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            size: 20,
                            color: AppColors.labelPurple,
                          ),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        )
                      : null,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
