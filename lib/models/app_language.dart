/// The interface languages; [name] is the saved and the locale code.
enum AppLanguage {
  kk('Қазақша'),
  ru('Русский'),
  en('English');

  const AppLanguage(this.label);

  /// The language's name in that language, so it is always recognizable.
  final String label;
}
