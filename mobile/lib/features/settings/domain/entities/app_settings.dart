/// Préférences de l'utilisateur, sans dépendance à Flutter.
class AppSettings {
  const AppSettings({this.languageCode = 'fr', this.darkMode = false});

  final String languageCode; // 'fr' (secours), 'ar', 'en'
  final bool darkMode;
}
