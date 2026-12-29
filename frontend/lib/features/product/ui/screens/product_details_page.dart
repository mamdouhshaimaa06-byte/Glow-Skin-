import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:glow_skin/shared/localization/locale_provider.dart';
import 'package:glow_skin/features/product/logic/product_controller.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/shared/widgets/gradient_button.dart';
import 'package:glow_skin/features/product/ui/widgets/ingredient_icon.dart';
import 'package:glow_skin/features/product/ui/widgets/product_l10n.dart';
import 'package:glow_skin/features/product/logic/models/product.dart';
import 'package:glow_skin/features/product/ui/widgets/product_image.dart';

/// صفحة تفاصيل المنتج (Figma: صفحة المنتج 1 و 2).
/// فوق: خلفية بنفسجي فاتح والمنتج في النص (ثابتين).
/// تحت: شيت أبيض بيطلع لفوق مع السكرول: الاسم والسعر + المكونات + منتجات مشابهة + اشترِ الآن.
class ProductDetailsPage extends StatefulWidget {
  final Product product;
  final List<Product> similarProducts;

  const ProductDetailsPage({
    super.key,
    required this.product,
    this.similarProducts = const [],
  });

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage>
    with SingleTickerProviderStateMixin {
  bool _favorite = false;

  // يبدأ بالمنتج اللي جاي من الروتين، وبعدها بيتحدّث من السيرفر (SD-10)
  late Product _product = widget.product;
  late List<Product> _similar = widget.similarProducts;
  bool _loading = true;

  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  )..repeat(reverse: true);
  late final Animation<double> _bob = Tween<double>(
    begin: -4,
    end: 4,
  ).animate(CurvedAnimation(parent: _float, curve: Curves.easeInOut));

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// SD-10: التفاصيل والمنتجات الشبيهة وحالة المفضلة، التلاتة في نفس الوقت (PERF)
  Future<void> _load() async {
    final lang = context.read<LocaleProvider>().languageCode;
    final id = widget.product.id;
    final data = await ProductController.loadDetails(id, lang: lang);
    if (!mounted) return;
    setState(() {
      if (data.product != null) _product = data.product!;
      if (data.similar != null) _similar = data.similar!;
      _favorite = data.favorite;
      _loading = false;
    });
  }

  /// SD-11: القلب بيتغير فورًا، ولو الطلب فشل بيرجع زي ما كان (PERF + AVL)
  Future<void> _toggleFavorite() async {
    final next = !_favorite;
    setState(() => _favorite = next);
    final ok = await ProductController.setFavorite(_product.id, next);
    if (!mounted || ok) return;
    setState(() => _favorite = !next);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.tr('favorite_failed'))));
  }

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  void _openSimilar(Product p) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProductDetailsPage(product: p)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = _product;
    final size = MediaQuery.sizeOf(context);
    final pad = MediaQuery.paddingOf(context);
    final h = size.height;

    // مقاسات Figma كانت على شاشة طولها 844
    final heroH = h * 530 / 844;
    final sheetTop = h * 476 / 844;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // ───── 1. الخلفية + المنتج (ثابتين) ─────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: heroH,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/product_hero_bg.jpg',
                  fit: BoxFit.cover,
                ),
                Positioned(
                  top: h * 100 / 844,
                  height: h * 352 / 844,
                  left: size.width * 0.2,
                  right: size.width * 0.2,
                  child: AnimatedBuilder(
                    animation: _bob,
                    builder: (_, child) => Transform.translate(
                      offset: Offset(0, _bob.value),
                      child: child,
                    ),
                    child: ProductImage(product: product, iconSize: 64),
                  ),
                ),
              ],
            ),
          ),

          // ───── 2. الشيت الأبيض (بيطلع مع السكرول) ─────
          Positioned.fill(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: sheetTop),
                  _Sheet(
                    product: product,
                    similar: _similar,
                    loading: _loading,
                    minHeight: h - pad.top - 60,
                    bottomInset: pad.bottom,
                    onOpenSimilar: _openSimilar,
                  ),
                ],
              ),
            ),
          ),

          // ───── 3. الهيدر: رجوع + العنوان + المفضلة ─────
          Positioned(
            top: pad.top + 4,
            left: 24,
            right: 24,
            child: SizedBox(
              height: 44,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Text(
                    context.tr('product_details'),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.titleDark,
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _CircleButton(
                      label: context.tr('back'),
                      onTap: () => Navigator.pop(context),
                      child: Icon(
                        Directionality.of(context) == TextDirection.rtl
                            ? Icons.chevron_right_rounded
                            : Icons.chevron_left_rounded,
                        size: 26,
                        color: AppColors.titleDark,
                      ),
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: _CircleButton(
                      label: _favorite
                          ? context.tr('remove_from_favorites')
                          : context.tr('add_to_favorites'),
                      onTap: _toggleFavorite,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        transitionBuilder: (c, a) =>
                            ScaleTransition(scale: a, child: c),
                        child: Icon(
                          _favorite ? Icons.favorite : Icons.favorite_border,
                          key: ValueKey(_favorite),
                          size: 22,
                          color: AppColors.favoriteRed,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet({
    required this.product,
    required this.similar,
    required this.loading,
    required this.minHeight,
    required this.bottomInset,
    required this.onOpenSimilar,
  });

  final Product product;
  final List<Product> similar;
  final bool loading;
  final double minHeight;
  final double bottomInset;
  final ValueChanged<Product> onOpenSimilar;

  /// المكوّن اللي اسمه مذكور في نص التحذير بيتعلّم "يُستخدم بحذر" (Figma)
  bool _warned(Ingredient ing) {
    final w = (product.warning ?? '').toLowerCase();
    if (w.isEmpty) return false;
    return (ing.name.isNotEmpty && w.contains(ing.name.toLowerCase())) ||
        (ing.nameEn.isNotEmpty && w.contains(ing.nameEn.toLowerCase()));
  }

  @override
  Widget build(BuildContext context) {
    final warning = product.warning ?? '';
    final anyWarned = product.ingredients.any(_warned);

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: minHeight),
      padding: EdgeInsets.only(top: 9, bottom: bottomInset + 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4B2E83).withValues(alpha: 0.10),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ───── المقبض ─────
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.sheetHandle,
                borderRadius: BorderRadius.circular(2.5),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ───── الاسم + السعر ─────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    context.pProductName(product),
                    style: const TextStyle(
                      fontSize: 26,
                      height: 1.3,
                      fontWeight: FontWeight.w800,
                      color: AppColors.titleDark,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('price_label'),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.subtitleGrey,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        context.pPrice(product.price),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.titleDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // تحذير مش مربوط بمكوّن معين: يفضل يظهر (عشان المعلومة ما تضيعش)
          if (warning.isNotEmpty && !anyWarned) ...[
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _WarningNote(
                label: context.tr('usage_warning'),
                text: warning,
              ),
            ),
          ],
          const SizedBox(height: 22),

          // ───── المكونات ─────
          _IngredientsSection(
            ingredients: product.ingredients,
            isWarned: _warned,
          ),

          // ───── منتجات مشابهة ─────
          if (loading || similar.isNotEmpty) ...[
            const SizedBox(height: 22),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                context.tr('similar_products'),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.titleDark,
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 186,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: loading ? 3 : similar.length,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (_, i) {
                  if (loading) return const _SimilarPlaceholderCard();
                  final p = similar[i];
                  return _SimilarCard(
                    product: p,
                    onTap: () => onOpenSimilar(p),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 16),

          // ───── اشترِ الآن ─────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: GradientButton(
              label: context.tr('buy_now'),
              height: 52,
              onPressed: () {},
            ),
          ),
        ],
      ),
    );
  }
}

/// المكونات: أول ٤ بس، و"عرض الكل" بيفتح الباقي
class _IngredientsSection extends StatefulWidget {
  const _IngredientsSection({
    required this.ingredients,
    required this.isWarned,
  });

  final List<Ingredient> ingredients;
  final bool Function(Ingredient) isWarned;

  @override
  State<_IngredientsSection> createState() => _IngredientsSectionState();
}

class _IngredientsSectionState extends State<_IngredientsSection> {
  static const _collapsed = 4;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final all = widget.ingredients;
    final items = _all ? all : all.take(_collapsed).toList();
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              Text(
                context.tr('ingredients_title'),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.titleDark,
                ),
              ),
              const Spacer(),
              if (all.length > _collapsed)
                GestureDetector(
                  onTap: () => setState(() => _all = !_all),
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    children: [
                      Text(
                        context.tr(_all ? 'show_less' : 'view_all'),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.productPrice,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        rtl
                            ? Icons.chevron_left_rounded
                            : Icons.chevron_right_rounded,
                        size: 18,
                        color: AppColors.productPrice,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                // خط فاصل تحت الكلام بس، ومش جنب الصف المتعلّم
                if (i > 0 &&
                    !widget.isWarned(items[i - 1]) &&
                    !widget.isWarned(items[i]))
                  const Padding(
                    padding: EdgeInsetsDirectional.only(start: 66, end: 8),
                    child: Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.productDivider,
                    ),
                  )
                else if (i > 0)
                  const SizedBox(height: 2),
                _IngredientRow(
                  ingredient: items[i],
                  warned: widget.isWarned(items[i]),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _IngredientRow extends StatelessWidget {
  const _IngredientRow({required this.ingredient, required this.warned});

  final Ingredient ingredient;
  final bool warned;

  @override
  Widget build(BuildContext context) {
    final benefit = context.pIngredient(
      ingredient.benefit ?? '',
      ingredient.benefitEn ?? '',
    );

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: warned
          ? BoxDecoration(
              color: AppColors.warnRowBg,
              borderRadius: BorderRadius.circular(20),
            )
          : null,
      child: Row(
        children: [
          IngredientIcon(ingredient: ingredient, highlighted: warned),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.pIngredient(ingredient.name, ingredient.nameEn),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.titleDark,
                        ),
                      ),
                    ),
                    if (warned) ...[
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.warning_rounded,
                        size: 18,
                        color: AppColors.warnIcon,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        context.tr('use_with_caution'),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.warnText,
                        ),
                      ),
                    ],
                  ],
                ),
                if (benefit.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    context.pIngredientDesc(benefit),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: warned
                          ? AppColors.warnDesc
                          : AppColors.subtitleGrey,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.label,
    required this.onTap,
    required this.child,
  });

  final String label;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _SimilarCard extends StatelessWidget {
  const _SimilarCard({required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final desc = context.pProductDesc(product);
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 160,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 112,
              width: double.infinity,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.similarCardBg,
                borderRadius: BorderRadius.circular(26),
              ),
              child: ProductImage(product: product, iconSize: 36),
            ),
            const SizedBox(height: 8),
            Text(
              context.pProductName(product),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.titleDark,
              ),
            ),
            if (desc.isNotEmpty)
              Text(
                desc,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.subtitleGrey,
                ),
              ),
            const SizedBox(height: 4),
            Text(
              context.pPrice(product.price),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.productPrice,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SimilarPlaceholderCard extends StatelessWidget {
  const _SimilarPlaceholderCard();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 112,
            decoration: BoxDecoration(
              color: AppColors.similarCardBg,
              borderRadius: BorderRadius.circular(26),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            height: 12,
            width: 110,
            decoration: BoxDecoration(
              color: AppColors.similarCardBg,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 10,
            width: 70,
            decoration: BoxDecoration(
              color: AppColors.similarCardBg,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
        ],
      ),
    );
  }
}

/// تحذير مش مربوط بمكوّن: نفس لون صف التحذير في Figma
class _WarningNote extends StatelessWidget {
  const _WarningNote({required this.label, required this.text});

  /// للـ screen reader بس ("تنبيه الاستخدام")
  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.warnRowBg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.warning_rounded,
              size: 18,
              color: AppColors.warnIcon,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                  color: AppColors.warnDesc,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
