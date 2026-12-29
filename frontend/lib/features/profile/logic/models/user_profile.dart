/// المستخدمة كما يرجعها GET /auth/me
class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    this.hasPassword = true,
    this.skinGoals = const [],
    this.currentProducts = const [],
    this.avatarUrl,
  });

  final String name;
  final String email;

  /// false = حساب Google (مفيش باسورد عندنا)
  final bool hasPassword;
  final List<String> skinGoals;
  final List<String> currentProducts;

  /// لسه مش متاح في الباك (PUT /auth/me/photo)
  final String? avatarUrl;

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
    name: (j['name'] ?? '').toString(),
    email: (j['email'] ?? '').toString(),
    hasPassword: j['has_password'] != false,
    skinGoals:
        (j['skin_goals'] as List?)?.map((e) => '$e').toList() ?? const [],
    currentProducts:
        (j['current_products'] as List?)?.map((e) => '$e').toList() ?? const [],
    avatarUrl: j['photo_url'],
  );
}

/// كل اللي صفحة "حسابي" بتعرضه
class AccountSummary {
  const AccountSummary({
    required this.profile,
    this.skinType,
    this.lastScore,
    this.lastAnalysisDate,
    this.concernsCount,
    this.streak = 0,
    this.favoritesCount = 0,
  });

  final UserProfile profile;

  /// oily / dry / normal / combination (من آخر تحليل)
  final String? skinType;
  final int? lastScore;

  /// تاريخ آخر تحليل (null لو مفيش تحليلات)
  final DateTime? lastAnalysisDate;

  /// عدد المشاكل الظاهرة في آخر تحليل
  final int? concernsCount;

  /// أيام التزام متتالية بالروتين — FR-25
  final int streak;
  final int favoritesCount;
}
