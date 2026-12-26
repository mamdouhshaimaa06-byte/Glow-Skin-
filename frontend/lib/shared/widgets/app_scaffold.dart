import 'package:flutter/material.dart';
import 'package:glow_skin/shared/widgets/app_background.dart';

/// الـ Scaffold الموحد لكل الصفحات = AppBackground + Scaffold شفاف.
/// المكان: lib/core/widgets/app_scaffold.dart
///
/// في أي صفحة غيّري كلمة `Scaffold(` لـ `AppScaffold(` وامسحي أي خلفية
/// خاصة بالصفحة (Container بـ gradient، GlowBackground، blobs...).
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.resizeToAvoidBottomInset,
    this.extendBodyBehindAppBar = false,
    this.glowRadius = 0.8,
  });

  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final bool? resizeToAvoidBottomInset;
  final bool extendBodyBehindAppBar;
  final double glowRadius;

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      glowRadius: glowRadius,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: appBar,
        body: body,
        bottomNavigationBar: bottomNavigationBar,
        floatingActionButton: floatingActionButton,
        resizeToAvoidBottomInset: resizeToAvoidBottomInset,
        extendBodyBehindAppBar: extendBodyBehindAppBar,
      ),
    );
  }
}
