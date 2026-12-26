import 'package:flutter/material.dart';
import 'package:glow_skin/app/main_shell.dart';
import 'package:glow_skin/features/auth/ui/screens/forget_page.dart';
import 'package:glow_skin/features/auth/ui/screens/login_page.dart';
import 'package:glow_skin/features/auth/ui/screens/privacy_policy_page.dart';
import 'package:glow_skin/features/auth/ui/screens/register_page.dart';
import 'package:glow_skin/features/preferences/logic/startup_navigator.dart';
import 'package:glow_skin/features/preferences/ui/language_switcher.dart';
import 'package:glow_skin/features/product/ui/screens/favorites_page.dart';
import 'package:glow_skin/features/preferences/ui/onboarding/onboarding_page.dart';
import 'package:glow_skin/features/preferences/ui/onboarding/onboarding_page_three.dart';
import 'package:glow_skin/features/preferences/ui/onboarding/onboarding_page_two.dart';
import 'package:glow_skin/features/preferences/ui/splash/splash_screen.dart';
import 'package:glow_skin/shared/navigation/app_routes.dart';

/// App Shell → AppRouter: جدول الشاشات (اسم → شاشة).
///
/// هو الوحيد اللي يعرف شاشات كل الـ modules. أي module تاني بيروح لشاشة
/// بالاسم بس (AppRoutes)، فمفيش module بيعمل import لصفحة module تاني.
class AppRouter {
  AppRouter._();

  static const initialRoute = AppRoutes.splash;

  static Map<String, WidgetBuilder> get routes => {
    AppRoutes.splash: (context) => SplashScreen(
      onFinished: () async {
        final next = await StartupNavigator.firstRoute();
        if (!context.mounted) return;
        Navigator.pushReplacementNamed(context, next);
      },
    ),
    AppRoutes.onboarding: (_) => const ScanPage(),
    AppRoutes.onboarding2: (_) => const OnboardingPageTwo(),
    AppRoutes.onboarding3: (_) => const OnboardingPageThree(),
    AppRoutes.register: (_) => const RegisterPage(),
    AppRoutes.login: (_) => const LoginPage(),
    AppRoutes.forgotPassword: (_) => const ForgotPasswordPage(),
    AppRoutes.privacyPolicy: (_) => const PrivacyPolicyPage(),
    AppRoutes.favorites: (_) => const FavoritesPage(),
    AppRoutes.language: (_) => const LanguageSwitcherPage(),

    // الـ shell بالـ 4 tabs. ممكن ييجي معاه ShellArgs (أو رقم الـ tab)
    AppRoutes.home: (context) {
      final args = ModalRoute.of(context)?.settings.arguments;
      final shell = args is ShellArgs
          ? args
          : ShellArgs(tab: args is int ? args : MainTab.home);
      return MainShell(
        initialTab: shell.tab,
        refreshRoutine: shell.refreshRoutine,
      );
    },
  };
}
