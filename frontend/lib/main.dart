import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_theme.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/app/app_router.dart';
import 'package:glow_skin/shared/navigation/app_routes.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:glow_skin/shared/localization/locale_provider.dart';
import 'package:glow_skin/shared/network/api_client.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final localeProvider = LocaleProvider();
  await localeProvider.loadLocale();

  // ApiClient: لغة كل طلب + لو جه 401 (الجلسة انتهت) نرجع Login برسالة (SEC)
  ApiClient.currentLanguage = () => localeProvider.languageCode;
  ApiClient.onUnauthorized = () {
    final ar = localeProvider.languageCode == 'ar';
    AppRoutes.navigatorKey.currentState?.pushNamedAndRemoveUntil(
      AppRoutes.login,
      (route) => false,
    );
    AppRoutes.messengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(
          ar
              ? 'انتهت الجلسة، سجّلي دخول تاني'
              : 'Your session ended, please log in again',
        ),
      ),
    );
  };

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
          title: 'Glowy Skin',
          navigatorKey: AppRoutes.navigatorKey,
          scaffoldMessengerKey: AppRoutes.messengerKey,
          theme: AppTheme.forLang(localeProvider.languageCode),
          debugShowCheckedModeBanner: false,
          locale: localeProvider.locale,
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            AppStrings.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],

          initialRoute: AppRouter.initialRoute,
          routes: AppRouter.routes,
        );
      },
    );
  }
}
