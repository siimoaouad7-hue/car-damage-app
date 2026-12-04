/// Numéro de mobile marocain : indicatif +212 puis 9 chiffres commençant
/// par 5, 6 ou 7 (ex. 6 12 34 56 78). Le 0 national initial est accepté.
abstract final class MoroccanPhone {
  static const dialCode = '+212';
  static const digitsLength = 9;

  static final _valid = RegExp(r'^[567]\d{8}$');

  /// Garde uniquement les chiffres et retire le 0 initial ou l'indicatif.
  static String digitsOf(String input) {
    var d = input.replaceAll(RegExp(r'\D'), '');
    if (d.startsWith('212')) d = d.substring(3);
    if (d.startsWith('0')) d = d.substring(1);
    return d;
  }

  /// Les 9 chiffres nationaux, ou null si le numéro n'est pas valide.
  static String? normalize(String input) {
    final d = digitsOf(input);
    return _valid.hasMatch(d) ? d : null;
  }

  /// Groupes 1-2-2-2-2 au fil de la saisie : « 6 12 34 56 78 ».
  static String format(String input) {
    final d = digitsOf(input);
    final limited = d.length > digitsLength ? d.substring(0, digitsLength) : d;
    final buf = StringBuffer();
    for (var i = 0; i < limited.length; i++) {
      if (i == 1 || (i > 1 && (i - 1) % 2 == 0)) buf.write(' ');
      buf.write(limited[i]);
    }
    return buf.toString();
  }
}
