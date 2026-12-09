/// Ouvre une autre application : messagerie, téléphone, itinéraire.
/// Les écrans dépendent de cette interface, pas d'url_launcher.
abstract interface class ExternalLinks {
  Future<void> openMailbox();
  Future<void> call(String phoneNumber);

  /// Itinéraire vers une adresse (Google Maps).
  Future<void> directions(String destination);

  /// Page web dans le navigateur (sources citées dans les crédits).
  Future<void> openWeb(String url);
}
