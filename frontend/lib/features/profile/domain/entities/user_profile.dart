class UserProfile {
  final String name;
  final String email;
  final String? avatarUrl;
  final bool isDarkMode;
  final String language;

  const UserProfile({
    required this.name,
    required this.email,
    this.avatarUrl,
    this.isDarkMode = false,
    this.language = 'English',
  });

  UserProfile copyWith({
    String? name,
    String? email,
    String? avatarUrl,
    bool? isDarkMode,
    String? language,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      language: language ?? this.language,
    );
  }
}
