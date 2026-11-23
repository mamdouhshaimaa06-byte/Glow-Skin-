import 'package:flutter/material.dart';
import 'package:glow_skin/core/constants/app_colors.dart';
import 'package:glow_skin/core/localization/app_strings.dart';
import 'package:glow_skin/features/onboarding/presentation/widgets/cleanser_bottle.dart';
import 'package:glow_skin/features/onboarding/presentation/widgets/cream_jar.dart';
import 'package:glow_skin/features/onboarding/presentation/widgets/serum_bottle.dart';
import '../../domain/entities/routine_step.dart';
import 'product_l10n.dart';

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

  Widget _productWidget(String productType) {
    switch (productType) {
      case 'cleanser':
        return const SizedBox(width: 80, height: 150, child: CleanserBottle());
      case 'serum':
        return const SizedBox(width: 100, height: 200, child: SerumBottle());
      case 'cream':
        return const SizedBox(width: 90, height: 80, child: CreamJar());
      default:
        return const SizedBox(width: 100, height: 210, child: CleanserBottle());
    }
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final type = step.productType;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface, // 👈
        borderRadius: BorderRadius.circular(18),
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
          Container(
            width: 64,
            height: 64,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.bgPurpleSoft.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(14),
            ),
            child: FittedBox(fit: BoxFit.contain, child: _productWidget(type)),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.pStepLabel(type, step.stepLabel),
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: isRtl ? 0 : 0.6,
                    color: AppColors.brandPurple,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  context.pName(type, step.title),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.titleDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  context.pDesc(type, step.description),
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
                      context.pPrice(step.price),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandPurple,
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
                color: step.isCompleted
                    ? AppColors.brandPurple
                    : Colors.transparent,
                border: Border.all(color: AppColors.mutedLilac, width: 1.6),
              ),
              child: step.isCompleted
                  ? const Icon(
                      Icons.check,
                      size: 14,
                      color: AppColors.surface,
                    ) // 👈
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
