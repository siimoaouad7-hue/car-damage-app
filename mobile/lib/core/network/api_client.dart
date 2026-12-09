/// Client HTTP de l'application.
///
/// Les datasources dépendent de cette interface, pas de Dio : on peut changer
/// de bibliothèque HTTP ou injecter un faux client dans les tests.
/// Toute erreur est levée sous forme de Failure (core/error/failures.dart).
abstract interface class ApiClient {
  Future<dynamic> get(String path, {Map<String, dynamic>? query});

  Future<dynamic> post(String path, {Object? data});

  Future<dynamic> delete(String path);

  /// Envoi d'un fichier (multipart/form-data) sous le champ [field].
  Future<dynamic> upload(
    String path, {
    required List<int> bytes,
    required String filename,
    String field = 'file',
  });
}
