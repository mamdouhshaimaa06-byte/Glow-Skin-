import 'package:flutter/material.dart';
import 'package:glow_skin/features/product/ui/widgets/product_image.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/features/routine/logic/models/routine_step.dart';
import 'package:glow_skin/features/product/ui/widgets/product_l10n.dart';

class RoutineStepCard extends StatelessWidget {
  final RoutineStep step;
  final VoidCallback onToggle;
  final VoidCallback onViewProduct;

  const RoutineStepCard({
    super.key,
    required this.step,
    required this.onToggle,
    required this.onViewProduct,
  });

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final product = step.product;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFF1ECFA)),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandPurple.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 👇 الصورة
          // Figma: صندوق أبيض بحد بنفسجي فاتح
          Container(
            width: 76,
            height: 88,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE6DDF7)),
            ),
            child: ProductImage(product: product, iconSize: 28),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.stepLabel,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: isRtl ? 0 : 0.6,
                    color: AppColors.brandPurple,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  context.pProductName(product),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.titleDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  context.pProductDesc(product),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppColors.labelPurple,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      context.pPrice(product.price),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF8B4CEF),
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: onViewProduct,
                      child: Row(
                        children: [
                          Text(
                            context.tr('view_product'),
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.brandPurple,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Transform.flip(
                            flipX: isRtl,
                            child: const Icon(
                              Icons.arrow_outward,
                              size: 12,
                              color: AppColors.brandPurple,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          GestureDetector(
            onTap: onToggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 26,
              height: 26,
              margin: const EdgeInsetsDirectional.only(start: 6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: step.completed ? const Color(0xFF8B4CEF) : Colors.white,
                border: Border.all(
                  color: step.completed ? const Color(0xFF8B4CEF) : const Color(0xFFB9A6E6),
                  width: 1.6,
                ),
              ),
              child: step.completed
                  ? const Icon(Icons.check, size: 14, color: AppColors.surface)
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
