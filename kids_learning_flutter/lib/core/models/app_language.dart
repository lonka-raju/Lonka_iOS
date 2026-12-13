enum AppLang {
  en('en', 'en-US', 'English'),
  te('te', 'te-IN', 'తెలుగు'),
  hi('hi', 'hi-IN', 'हिन्दी');

  const AppLang(this.code, this.ttsLocale, this.nativeName);

  final String code;
  final String ttsLocale;
  final String nativeName;

  static AppLang fromCode(String? code) => AppLang.values.firstWhere(
        (l) => l.code == code,
        orElse: () => AppLang.en,
      );
}
