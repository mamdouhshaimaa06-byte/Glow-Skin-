import 'package:glow_skin/shared/config/app_config.dart';
import 'package:glow_skin/shared/network/api_client.dart';

/// Product module → Data layer: Product Service (:5003) — SD-10, SD-11
class ProductApi {
  ProductApi._();

  static ApiClient get _c => ApiClient.instance;
  static String get _url => AppConfig.productUrl;

  static Future<Map<String, dynamic>> getProducts({
    String? skinType,
    List<int>? ids,
  }) async {
    var query = '';
    if (ids != null && ids.isNotEmpty) {
      query = '?ids=${ids.join(',')}';
    } else if (skinType != null) {
      query = '?skinType=$skinType';
    }
    final r = await _c.get('$_url/products$query');
    return r.toMap();
  }

  /// المنتج + أول 4 مكونات + التحذير، بلغة التطبيق
  static Future<Map<String, dynamic>> getProductDetails(
    int id, {
    String lang = 'ar',
  }) async {
    final r = await _c.get('$_url/products/$id?lang=$lang');
    return r.toMap();
  }

  /// لحد 6 منتجات شبهه
  static Future<Map<String, dynamic>> getSimilarProducts(
    int id, {
    String lang = 'ar',
  }) async {
    final r = await _c.get('$_url/products/$id/similar?lang=$lang');
    return r.toMap();
  }

  /// المفضلة بتاعة المستخدمة (اللي في الـ token) — FR-24
  static Future<Map<String, dynamic>> getFavorites({String lang = 'ar'}) async {
    final r = await _c.get('$_url/products/favorites?lang=$lang');
    return r.toMap();
  }

  static Future<bool> isFavorite(int id) async {
    final r = await _c.get('$_url/products/$id/favorite');
    return r.ok && r.data is Map && r.data['favorite'] == true;
  }

  /// POST (إضافة) أو DELETE (حذف). الـ user id بياخده السيرفر من الـ token (SEC)
  static Future<bool> setFavorite(int id, bool favorite) async {
    final url = '$_url/products/$id/favorite';
    final r = favorite ? await _c.post(url) : await _c.delete(url);
    return r.ok;
  }
}
