import 'package:flutter/foundation.dart';
import 'package:glow_skin/features/product/data/product_api.dart';
import 'package:glow_skin/features/product/logic/models/product.dart';

/// Product module → Logic layer: صفحة المفضلة (FR-24, SD-11)
class FavoritesController extends ChangeNotifier {
  FavoritesController({this.lang = 'ar'}) {
    load();
  }

  final String lang;
  List<Product> _items = [];
  bool _loading = true;
  bool _failed = false;

  List<Product> get items => _items;
  bool get isLoading => _loading;
  bool get failed => _failed;

  Future<void> load() async {
    _loading = true;
    _failed = false;
    notifyListeners();
    final r = await ProductApi.getFavorites(lang: lang);
    if (r['success'] == true) {
      _items = (r['data'] as List).map((j) => Product.fromJson(j)).toList();
    } else {
      _failed = true;
    }
    _loading = false;
    notifyListeners();
  }

  /// بيختفي فورًا، ولو السيرفر رفض بيرجع مكانه (PERF + AVL)
  Future<bool> remove(Product p) async {
    final index = _items.indexWhere((x) => x.id == p.id);
    if (index < 0) return true;
    _items = [..._items]..removeAt(index);
    notifyListeners();
    final ok = await ProductApi.setFavorite(p.id, false);
    if (!ok) {
      _items = [..._items]..insert(index, p);
      notifyListeners();
    }
    return ok;
  }
}
