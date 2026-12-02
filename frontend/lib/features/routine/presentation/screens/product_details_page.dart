import 'package:flutter/material.dart';
import 'package:glow_skin/core/constants/app_colors.dart';
import 'package:glow_skin/core/localization/app_strings.dart';
import 'package:glow_skin/core/widgets/app_background.dart';
import 'package:glow_skin/core/widgets/gradient_button.dart';
import 'package:glow_skin/core/services/api_service.dart';
import '../../domain/entities/product.dart';
import '../widgets/product_l10n.dart';

class ProductDetailsPage extends StatefulWidget {
  final Product product;

  const ProductDetailsPage({super.key, required this.product});

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage>
    with SingleTickerProviderStateMixin {
  static const double _scrolledAfter = 120;

  bool _favorite = false;
  bool _scrolled = false;
  bool _loadingIngredients = true;
  List<Ingredient> _ingredients = [];
  int _totalIngredients = 0;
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
    _loadIngredients();
  }

  Future<void> _loadIngredients() async {
    final result = await ApiService.getProductDetails(widget.product.id);
    print('🔍 [ProductDetails] Result: $result'); // 👈 ضيفي ده
    if (!mounted) return;
    setState(() {
      _loadingIngredients = false;
      if (result['success']) {
        final data = result['data'];
        print(
          '🔍 [ProductDetails] Ingredients: ${data['ingredients']}',
        ); // 👈 ضيفي ده
        _ingredients =
            (data['ingredients'] as List?)
                ?.map((i) => Ingredient.fromJson(i))
                .toList() ??
            [];
        _totalIngredients = data['totalIngredients'] ?? 0;
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _float.dispose();
    super.dispose();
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
              // Header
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
                        // Hero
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
                                    child:
                                        product.imageUrl != null &&
                                            product.imageUrl!.isNotEmpty
                                        ? Image.asset(
                                            product.imageUrl!,
                                            fit: BoxFit.contain,
                                          )
                                        : const Icon(
                                            Icons.image,
                                            size: 60,
                                            color: AppColors.brandPurple,
                                          ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // White sheet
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
                            color: AppColors.productSheetBg,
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
                                      alignment: _scrolled
                                          ? AlignmentDirectional.centerStart
                                          : AlignmentDirectional.center,
                                      child: Text(
                                        product.step ?? '',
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
                                      alignment: _scrolled
                                          ? AlignmentDirectional.centerStart
                                          : AlignmentDirectional.center,
                                      child: Text(
                                        context.pProductName(product),
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.titleDark,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    if (product.brand != null)
                                      Text(
                                        product.brand!,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: AppColors.labelPurple,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 22),

                              // Ingredients card
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: _IngredientsCard(
                                  ingredients: _ingredients,
                                  title: context.tr('key_ingredients'),
                                  viewAllText: context.tr(
                                    'view_all_ingredients',
                                  ),
                                  totalIngredients: _totalIngredients,
                                  isLoading: _loadingIngredients,
                                  onViewAll: () {},
                                ),
                              ),
                              const SizedBox(height: 26),

                              // Buy Now
                              SizedBox(
                                width: 224,
                                child: GradientButton(
                                  label:
                                      '${context.tr('buy_now')} · ${context.pPrice(product.price)}',
                                  onPressed: () {},
                                ),
                              ),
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
  final List<Ingredient> ingredients;
  final VoidCallback onViewAll;
  final String title;
  final String viewAllText;
  final int totalIngredients;
  final bool isLoading;

  const _IngredientsCard({
    required this.ingredients,
    required this.onViewAll,
    required this.title,
    required this.viewAllText,
    required this.totalIngredients,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (ingredients.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          context.tr('no_ingredients'),
          style: const TextStyle(color: AppColors.labelPurple),
        ),
      );
    }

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
                            ingredients[i].name,
                            ingredients[i].nameEn,
                          ),
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.titleDark,
                          ),
                        ),
                        if ((ingredients[i].benefit ??
                                ingredients[i].benefitEn ??
                                '')
                            .isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            context.pIngredientDesc(
                              ingredients[i].benefit ??
                                  ingredients[i].benefitEn ??
                                  '',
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
          if (totalIngredients > ingredients.length) ...[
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
                  '$viewAllText ($totalIngredients)',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brandPurple,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
