import 'package:flutter/material.dart';
import 'package:glow_skin/features/product/ui/widgets/product_image.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';
import 'package:glow_skin/features/routine/logic/models/routine_step.dart';
import 'package:glow_skin/features/product/ui/widgets/product_l10n.dart';

/// كارت خطوة في الروتين (Figma: 09 الروتين - الصباح).
/// صورة المنتج + الاسم + وصف قصير + دايرة "خلصت".
/// الضغط على الكارت بيفتح تفاصيل المنتج، والدايرة بتعلّم الخطوة.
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
    final product = step.product;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.fieldBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onViewProduct,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                // ───── صورة المنتج ─────
                Container(
                  width: 65,
                  height: 79,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.productBoxBorder),
                  ),
                  child: ProductImage(product: product, iconSize: 26),
                ),
                const SizedBox(width: 12),

                // ───── الاسم + الوصف ─────
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        context.pProductName(product),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.titleDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.pProductDesc(product),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.subtitleGrey,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),

                // ───── دايرة "خلصت" ─────
                GestureDetector(
                  onTap: onToggle,
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.all(4), // مساحة ضغط أكبر
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: step.completed
                            ? AppColors.routineDone
                            : Colors.white,
                        border: step.completed
                            ? null
                            : Border.all(
                                color: AppColors.routineTodo,
                                width: 2,
                              ),
                      ),
                      child: step.completed
                          ? const Icon(
                              Icons.check_rounded,
                              size: 17,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
