/// Préférences de l'utilisateur, sans dépendance à Flutter.
class AppSettings {
  const AppSettings({this.languageCode = 'fr'});

  final String languageCode; // 'fr' (secours), 'ar', 'en'
}
