import 'package:flutter/material.dart';
import 'package:glow_skin/core/constants/app_colors.dart';
import 'package:glow_skin/core/localization/app_strings.dart';
import 'package:glow_skin/core/widgets/app_background.dart';
import 'package:glow_skin/core/widgets/gradient_button.dart'; // 👈 ضفنا الزرار الموحد
import 'package:glow_skin/features/onboarding/presentation/widgets/cleanser_bottle.dart';
import 'package:glow_skin/features/onboarding/presentation/widgets/cream_jar.dart';
import 'package:glow_skin/features/onboarding/presentation/widgets/serum_bottle.dart';
import 'package:glow_skin/features/routine/presentation/widgets/product_l10n.dart';
import '../../domain/entities/product.dart';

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

Widget _bottleFor(String type) {
  switch (type) {
    case 'serum':
      return const SerumBottle();
    case 'cream':
      return const CreamJar();
    case 'cleanser':
    default:
      return const CleanserBottle();
  }
}

class _ProductDetailsPageState extends State<ProductDetailsPage>
    with SingleTickerProviderStateMixin {
  static const double _scrolledAfter = 120;

  bool _favorite = false;
  bool _scrolled = false;
  final ScrollController _scroll = ScrollController();

  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  )..repeat(reverse: true);
  late final Animation<double> _bob = Tween<double>(
    begin: -5,
    end: 5,
  ).animate(CurvedAnimation(parent: _float, curve: Curves.easeInOut));

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final scrolled = _scroll.offset > _scrolledAfter;
      if (scrolled != _scrolled) setState(() => _scrolled = scrolled);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _float.dispose();
    super.dispose();
  }

  void _openSimilar(Product p) {
    final others = [
      widget.product,
      ...widget.similarProducts,
    ].where((x) => x.id != p.id).toList();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailsPage(product: p, similarProducts: others),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // ───── 1. Header ─────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Row(
                  children: [
                    _CircleButton(
                      label: context.tr('back'),
                      onTap: () => Navigator.pop(context),
                      child: const Icon(
                        Icons.arrow_back_ios_new,
                        size: 16,
                        color: AppColors.titleDark,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.surface.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Text(
                          context.tr('product_details'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.titleDark,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    _CircleButton(
                      label: _favorite
                          ? context.tr('remove_from_favorites')
                          : context.tr('add_to_favorites'),
                      onTap: () => setState(() => _favorite = !_favorite),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        transitionBuilder: (c, a) =>
                            ScaleTransition(scale: a, child: c),
                        child: Icon(
                          _favorite ? Icons.favorite : Icons.favorite_border,
                          key: ValueKey(_favorite),
                          size: 20,
                          color: _favorite
                              ? AppColors.brandPink
                              : AppColors.brandPurple,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: LayoutBuilder(
                  builder: (context, viewport) => SingleChildScrollView(
                    controller: _scroll,
                    child: Column(
                      children: [
                        // ───── 2. Hero ─────
                        Padding(
                          padding: const EdgeInsets.only(top: 4, bottom: 26),
                          child: Container(
                            width: 226,
                            height: 206,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(40),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppColors.surface.withValues(alpha: 0.45),
                                  AppColors.bgPinkSoft.withValues(alpha: 0.7),
                                ],
                              ),
                              border: Border.all(
                                color: AppColors.surface.withValues(alpha: 0.7),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.brandPurple.withValues(
                                    alpha: 0.08,
                                  ),
                                  blurRadius: 24,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Positioned(
                                  bottom: 22,
                                  child: Container(
                                    width: 76,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(50),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.titleDark.withValues(
                                            alpha: 0.2,
                                          ),
                                          blurRadius: 10,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                AnimatedBuilder(
                                  animation: _bob,
                                  builder: (_, child) => Transform.translate(
                                    offset: Offset(0, _bob.value),
                                    child: child,
                                  ),
                                  child: SizedBox(
                                    width: 100,
                                    height: 160,
                                    child: _bottleFor(product.productType),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // ───── 3. White sheet ─────
                        Container(
                          width: double.infinity,
                          constraints: BoxConstraints(
                            minHeight: viewport.maxHeight,
                          ),
                          padding: EdgeInsets.fromLTRB(
                            0,
                            24,
                            0,
                            MediaQuery.of(context).padding.bottom + 28,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors
                                .productSheetBg, // 👈 اللون اللي رجعناه
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(32),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.brandPurple.withValues(
                                  alpha: 0.10,
                                ),
                                blurRadius: 24,
                                offset: const Offset(0, -6),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                child: Column(
                                  children: [
                                    AnimatedAlign(
                                      duration: const Duration(
                                        milliseconds: 250,
                                      ),
                                      curve: Curves.easeOut,
                                      alignment: _scrolled
                                          ? AlignmentDirectional.centerStart
                                          : AlignmentDirectional.center,
                                      child: Text(
                                        context.pStepLabel(
                                          product.productType,
                                          product.stepLabel,
                                        ),
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: isRtl ? 0 : 0.6,
                                          color: AppColors.brandPurple,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    AnimatedAlign(
                                      duration: const Duration(
                                        milliseconds: 250,
                                      ),
                                      curve: Curves.easeOut,
                                      alignment: _scrolled
                                          ? AlignmentDirectional.centerStart
                                          : AlignmentDirectional.center,
                                      child: Text(
                                        context.pName(
                                          product.productType,
                                          product.name,
                                        ),
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.titleDark,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 22),

                              // ───── 4. Key ingredients card ─────
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: _IngredientsCard(
                                  ingredients: product.ingredients,
                                  title: context.tr('key_ingredients'),
                                  viewAllText: context.tr(
                                    'view_all_ingredients',
                                  ),
                                  onViewAll: () {},
                                ),
                              ),
                              const SizedBox(height: 26),

                              // ───── 5. Buy Now (باستخدام GradientButton) ─────
                              SizedBox(
                                width: 224,
                                child: GradientButton(
                                  label:
                                      '${context.tr('buy_now')} · ${context.pPrice(product.price)}',
                                  onPressed: () {},
                                ),
                              ),

                              // ───── 6. Similar products ─────
                              ...[
                                const SizedBox(height: 30),
                                Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                    ),
                                    child: Text(
                                      context.tr('similar_products'),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.titleDark,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  height: 172,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                    itemCount: widget.similarProducts.isEmpty
                                        ? 3
                                        : widget.similarProducts.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(width: 12),
                                    itemBuilder: (_, i) {
                                      if (widget.similarProducts.isEmpty) {
                                        return const _SimilarPlaceholderCard();
                                      }
                                      final p = widget.similarProducts[i];
                                      return _SimilarCard(
                                        product: p,
                                        onTap: () => _openSimilar(p),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ... باقي الكلاسات _CircleButton, _IngredientsCard, _SimilarCard, _SimilarPlaceholderCard زي ما هي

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
          decoration: BoxDecoration(
            color: AppColors.surface,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.brandPurple.withValues(alpha: 0.12),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _IngredientsCard extends StatelessWidget {
  const _IngredientsCard({
    required this.ingredients,
    required this.onViewAll,
    required this.title,
    required this.viewAllText,
  });

  final List<Ingredient> ingredients;
  final VoidCallback onViewAll;
  final String title;
  final String viewAllText;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandPurple.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.titleDark,
            ),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < ingredients.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                color: AppColors.mutedLilac.withValues(alpha: 0.3),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 11),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: AppColors.brandPurple,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.pIngredient(
                            ingredients[i].name, // 👈 عربي
                            ingredients[i].nameEn, // 👈 إنجليزي
                          ),
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.titleDark,
                          ),
                        ),
                        if ((ingredients[i].benefit ?? '').isNotEmpty ||
                            (ingredients[i].benefitEn ?? '').isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            context.pIngredientDesc(
                              // بنختار حسب اللغة: benefit أو benefitEn
                              (context.pIngredient(
                                ingredients[i].benefit ?? '',
                                ingredients[i].benefitEn ?? '',
                              )),
                            ),
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w400,
                              color: AppColors.labelPurple,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          Divider(
            height: 1,
            thickness: 1,
            color: AppColors.mutedLilac.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 4),
          Center(
            child: TextButton(
              onPressed: onViewAll,
              child: Text(
                viewAllText,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brandPurple,
                ),
              ),
            ),
          ),
        ],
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
    return SizedBox(
      width: 128,
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 78,
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.bgPurpleSoft, AppColors.bgPinkSoft],
                    ),
                  ),
                  child: FittedBox(
                    child: SizedBox(
                      width: 100,
                      height: 160,
                      child: _bottleFor(product.productType),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  context.pName(product.productType, product.name),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.25,
                    fontWeight: FontWeight.w700,
                    color: AppColors.titleDark,
                  ),
                ),
                const Spacer(),
                Text(
                  context.pPrice(product.price),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brandPurple,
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

class _SimilarPlaceholderCard extends StatelessWidget {
  const _SimilarPlaceholderCard();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 128,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 78,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.bgPurpleSoft, AppColors.bgPinkSoft],
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '[Product name]',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.25,
                fontWeight: FontWeight.w700,
                color: AppColors.titleDark,
              ),
            ),
            const Spacer(),
            const Text(
              '\$—',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.brandPurple,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
