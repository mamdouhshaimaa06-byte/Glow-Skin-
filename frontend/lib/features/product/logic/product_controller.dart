import 'package:glow_skin/features/product/data/product_api.dart';
import 'package:glow_skin/features/product/logic/models/product.dart';

/// اللي صفحة التفاصيل محتاجاه
class ProductDetails {
  const ProductDetails({this.product, this.similar = const [], this.favorite = false});

  /// null لو الطلب فشل (الصفحة تفضل بالداتا اللي معاها)
  final Product? product;
  final List<Product>? similar;
  final bool favorite;
}

/// Product module → Logic layer (SD-10, SD-11)
class ProductController {
  ProductController._();

  /// التفاصيل والمشابهة وحالة المفضلة، التلاتة في نفس الوقت (PERF)
  static Future<ProductDetails> loadDetails(int id, {String lang = 'ar'}) async {
    final results = await Future.wait([
      ProductApi.getProductDetails(id, lang: lang),
      ProductApi.getSimilarProducts(id, lang: lang),
      ProductApi.isFavorite(id),
    ]);
    final details = results[0] as Map<String, dynamic>;
    final similar = results[1] as Map<String, dynamic>;
    return ProductDetails(
      product: details['success'] == true ? Product.fromJson(details['data']) : null,
      similar: similar['success'] == true
          ? (similar['data'] as List).map((j) => Product.fromJson(j)).toList()
          : null,
      favorite: results[2] as bool,
    );
  }

  /// true لو اتحفظ في السيرفر
  static Future<bool> setFavorite(int productId, bool favorite) =>
      ProductApi.setFavorite(productId, favorite);
}
