import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';
import 'package:glow_skin/features/product/logic/models/product.dart';

/// صورة المنتج في كل الشاشات (الروتين، التفاصيل، المشابهة، المفضلة).
///
/// - لو السيرفر رجّع imageUrl (http) بنعرضها من السيرفر.
/// - غير كده: assets/images/products/{id}.png
/// - لو الصورة مش موجودة: أيقونة محايدة (مش رسمة منتج، عشان ما توهمش إنه المنتج الحقيقي).
class ProductImage extends StatelessWidget {
  const ProductImage({super.key, required this.product, this.iconSize = 32});

  final Product product;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final url = product.imageUrl ?? '';
    final fallback = Center(
      child: Icon(
        Icons.spa_outlined,
        size: iconSize,
        color: AppColors.brandPurple.withValues(alpha: 0.45),
      ),
    );

    if (url.startsWith('http')) {
      return Image.network(
        url,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    return Image.asset(
      url.isNotEmpty ? url : 'assets/images/products/${product.id}.png',
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}
