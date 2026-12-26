import 'package:flutter/material.dart';
import 'package:glow_skin/features/product/logic/favorites_controller.dart';
import 'package:glow_skin/features/product/logic/models/product.dart';
import 'package:glow_skin/features/product/ui/screens/product_details_page.dart';
import 'package:glow_skin/features/product/ui/widgets/product_image.dart';
import 'package:glow_skin/features/product/ui/widgets/product_l10n.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/shared/localization/locale_provider.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';
import 'package:glow_skin/shared/widgets/app_background.dart';
import 'package:glow_skin/shared/widgets/app_logo.dart';
import 'package:provider/provider.dart';

/// Figma: "المفضلة" — FR-24, SD-11
class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.read<LocaleProvider>().languageCode;
    return ChangeNotifierProvider(
      create: (_) => FavoritesController(lang: lang),
      child: const _FavoritesView(),
    );
  }
}

class _FavoritesView extends StatelessWidget {
  const _FavoritesView();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<FavoritesController>();

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: c.load,
            color: AppColors.brandPurple,
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                  sliver: SliverToBoxAdapter(child: _header(context, c.items.length)),
                ),
                if (c.isLoading)
                  const SliverFillRemaining(
                    child: Center(
                      child: CircularProgressIndicator(color: AppColors.brandPurple),
                    ),
                  )
                else if (c.failed)
                  SliverFillRemaining(
                    child: Center(
                      child: TextButton(onPressed: c.load, child: Text(context.tr('try_again'))),
                    ),
                  )
                else if (c.items.isEmpty)
                  SliverFillRemaining(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(30),
                        child: Text(
                          context.tr('favorites_empty'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.labelPurple, fontSize: 15),
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 14,
                        childAspectRatio: 0.66,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, i) => _FavoriteCard(product: c.items[i]),
                        childCount: c.items.length,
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

  Widget _header(BuildContext context, int count) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Align(alignment: AlignmentDirectional.centerStart, child: AppLogo(fontSize: 22)),
        const SizedBox(height: 14),
        Row(
          children: [
            Material(
              color: AppColors.surface,
              shape: const CircleBorder(),
              child: IconButton(
                tooltip: context.tr('back'),
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_ios_new, size: 16, color: AppColors.titleDark),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                context.tr('favorites'),
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppColors.titleDark,
                ),
              ),
            ),
            Text(
              context.tr('n_products').replaceAll('{n}', context.digits(count)),
              style: const TextStyle(color: AppColors.hint, fontSize: 13),
            ),
          ],
        ),
      ],
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  const _FavoriteCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ProductDetailsPage(product: product)),
          );
          // ممكن تكون شالته من المفضلة جوه التفاصيل
          if (context.mounted) context.read<FavoritesController>().load();
        },
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.bgSoftPurple),
                      ),
                      child: ProductImage(product: product, iconSize: 40),
                    ),
                    PositionedDirectional(
                      top: 6,
                      start: 6,
                      child: Material(
                        color: AppColors.bgSoftPink,
                        shape: const CircleBorder(),
                        child: IconButton(
                          tooltip: context.tr('remove_from_favorites'),
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(Icons.favorite, color: Color(0xFFED4880), size: 20),
                          onPressed: () async {
                            final ok = await context.read<FavoritesController>().remove(product);
                            if (!ok && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(context.trRead('favorite_failed'))),
                              );
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                context.pProductName(product),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.titleDark,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.pPrice(product.price),
                      style: const TextStyle(
                        color: AppColors.brandPurple,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: AppColors.hint, size: 20),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
