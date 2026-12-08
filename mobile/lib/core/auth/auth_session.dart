import 'package:flutter/foundation.dart';

/// Session de connexion, vue par le réseau (jeton) et le routeur (redirections).
///
/// Interface : le reste de l'app ne connaît pas Firebase. Elle prévient ses
/// écouteurs (le routeur) à chaque connexion, déconnexion ou confirmation d'e-mail.
abstract interface class AuthSession implements Listenable {
  /// Connecté ET e-mail confirmé : l'app peut appeler le serveur.
  bool get isSignedIn;

  /// Jeton à envoyer au serveur. Renouvelé tout seul avant expiration.
  Future<String?> idToken();

  Future<void> signOut();
}
