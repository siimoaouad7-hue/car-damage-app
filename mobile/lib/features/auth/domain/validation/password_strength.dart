/// Robustesse d'un mot de passe, affichée par une jauge à 4 segments.
enum PasswordStrength {
  none(0),
  weak(1),
  fair(2),
  good(3),
  strong(4);

  const PasswordStrength(this.segments);

  /// Nombre de segments allumés (0 à 4).
  final int segments;
}

/// Évalue la robustesse (règle simple et explicable) :
/// - moins de 8 caractères (minimum exigé) : faible ;
/// - puis +1 pour 10 caractères ou plus, +1 pour 3 types de caractères
///   (minuscules, majuscules, chiffres, symboles), +1 pour 12 caractères
///   et les 4 types.
class PasswordStrengthEvaluator {
  const PasswordStrengthEvaluator();

  static const _minLength = 8, _longLength = 10, _veryLongLength = 12;

  PasswordStrength evaluate(String password) {
    if (password.isEmpty) return PasswordStrength.none;
    if (password.length < _minLength) return PasswordStrength.weak;
    final variety = [
      RegExp(r'[a-z]'),
      RegExp(r'[A-Z]'),
      RegExp(r'\d'),
      RegExp(r'[^A-Za-z0-9]'),
    ].where((r) => r.hasMatch(password)).length;
    var score = 1;
    if (password.length >= _longLength) score++;
    if (variety >= 3) score++;
    if (password.length >= _veryLongLength && variety == 4) score++;
    return PasswordStrength.values[score];
  }
}
