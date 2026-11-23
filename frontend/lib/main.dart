import 'package:flutter/material.dart';
import 'package:glow_skin/core/constants/app_theme.dart';
import 'package:glow_skin/core/localization/app_strings.dart';
import 'package:glow_skin/core/services/api_service.dart';
import 'package:glow_skin/features/home/presentation/screens/home_page.dart';
import 'package:glow_skin/features/onboarding/presentation/screens/onboarding_page.dart';
import 'package:glow_skin/features/onboarding/presentation/screens/onboarding_page_two.dart';
import 'package:glow_skin/features/routine/presentation/screens/routine_page.dart';
import 'features/onboarding/presentation/screens/onboarding_page_three.dart';
import 'features/splash/presentation/screens/splash_screen.dart';
import 'features/auth/presentation/screens/register_page.dart';
import 'features/auth/presentation/screens/login_page.dart';
import 'package:glow_skin/features/profile/presentation/screens/profile_page.dart';
import 'features/auth/presentation/screens/forget_page.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'core/localization/locale_provider.dart';
import 'features/auth/presentation/screens/privacy_policy_page.dart';
import 'features/personalization/presentation/screens/questions_flow_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final localeProvider = LocaleProvider();
  await localeProvider.loadLocale();

  runApp(
    ChangeNotifierProvider.value(
      value: localeProvider,
      child: const GlowSkinApp(),
    ),
  );
}

class GlowSkinApp extends StatelessWidget {
  const GlowSkinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LocaleProvider>(
      builder: (context, localeProvider, child) {
        return MaterialApp(
          title: 'GlowSkin',
          theme: AppTheme.forLang(localeProvider.languageCode),
          debugShowCheckedModeBanner: false,
          locale: localeProvider.locale,
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            AppStrings.delegate, // ← ضيفي السطر ده
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],

          initialRoute: '/',
          routes: {
            '/': (context) => SplashScreen(
              onFinished: () async {
                // 👇 اللوجيك بتاعك (اللي كان في الـ Splash القديم)
                final seenOnboarding = await ApiService.hasSeenOnboarding();
                final loggedIn = await ApiService.isLoggedIn();

                if (!context.mounted) return;

                if (!seenOnboarding) {
                  Navigator.pushReplacementNamed(context, '/onboarding');
                } else if (loggedIn) {
                  Navigator.pushReplacementNamed(context, '/home');
                } else {
                  Navigator.pushReplacementNamed(context, '/login');
                }
              },
            ),
            '/onboarding': (context) => const ScanPage(),
            '/onboarding2': (context) => const OnboardingPageTwo(),
            '/onboarding3': (context) => const OnboardingPageThree(),
            '/register': (context) => const RegisterPage(),
            '/login': (context) => const LoginPage(),
            '/home': (context) => const HomePage(),
            '/routine': (context) => const RoutinePage(),
            '/profile': (context) => const ProfilePage(),
            '/forgot-password': (context) => const ForgotPasswordPage(),
            '/privacy-policy': (context) => const PrivacyPolicyPage(),
            '/questions': (context) => QuestionsFlowScreen(
              onFinish: (answers) {
                // 👇 بنروح للـ Home على طول (من غير ما نبعت للباك إند)
                Navigator.pushReplacementNamed(context, '/home');
              },
              onSkip: () {
                // 👇 لو داس Skip، بنروح للـ Home برضه
                Navigator.pushReplacementNamed(context, '/home');
              },
            ),
          },
        );
      },
    );
  }
}
