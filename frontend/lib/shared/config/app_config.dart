/// كل إعدادات الاتصال بالسيرفر في مكان واحد (Config في الـ Shared module).
///
/// عنوان السيرفر مش مكتوب في الكود: بيتحدد وقت التشغيل.
///   موبايل حقيقي:   flutter run --dart-define=API_HOST=192.168.1.7
///   Emulator:       flutter run            (الافتراضي 10.0.2.2 = جهازك من جوه الـ Emulator)
///   السيرفر الحقيقي: flutter build apk --dart-define=API_HOST=api.glowyskin.app --dart-define=API_SCHEME=https
class AppConfig {
  AppConfig._();

  static const String apiHost = String.fromEnvironment(
    'API_HOST',
    defaultValue: '10.0.2.2',
  );

  /// http على الجهاز بس. السيرفر الحقيقي لازم https (SEC: Encrypt data in transit)
  static const String apiScheme = String.fromEnvironment(
    'API_SCHEME',
    defaultValue: 'http',
  );

  static String _url(int port) => '$apiScheme://$apiHost:$port';

  static final String authUrl = _url(5001);
  static final String uploadUrl = _url(5002);
  static final String productUrl = _url(5003);
  static final String routineUrl = _url(5004);

  /// أقصى وقت لأي طلب عادي (PERF: Bound execution times)
  static const Duration requestTimeout = Duration(seconds: 10);

  /// التحليل: رفع الصورة + الموديلين (نفس الـ 30 ثانية اللي في SD-06)
  static const Duration analyzeTimeout = Duration(seconds: 30);
}
