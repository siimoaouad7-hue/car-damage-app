/// Numéro de mobile marocain : 9 chiffres nationaux commençant par 5, 6 ou 7.
/// Affiché comme on l'écrit au Maroc, avec le 0 (« 06 12 34 56 78 ») ;
/// envoyé au format international E.164 (« +212612345678 »), celui de
/// Firebase SMS.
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

  /// Chiffres nationaux à garder pendant la saisie (9 au plus), ou null si
  /// la frappe doit être refusée : un mobile/fixe marocain commence par
  /// 5, 6 ou 7. Un collage « +212 6 12… » ou « 06 12… » est accepté.
  static String? editableDigits(String input) {
    final d = digitsOf(input);
    if (d.isEmpty) return '';
    if (!_validFirst.hasMatch(d[0])) return null;
    return d.length > digitsLength ? d.substring(0, digitsLength) : d;
  }

  static final _validFirst = RegExp('[567]');

  /// Format E.164 (« +212612345678 »), ou null si le numéro n'est pas valide.
  static String? toE164(String input) {
    final d = normalize(input);
    return d == null ? null : '$dialCode$d';
  }

  /// Paires de chiffres avec le 0 national, au fil de la saisie :
  /// « 06 12 34 56 78 ». Vide si aucun chiffre.
  static String format(String input) {
    final d = digitsOf(input);
    if (d.isEmpty) return '';
    final limited = '0${d.length > digitsLength ? d.substring(0, digitsLength) : d}';
    final buf = StringBuffer();
    for (var i = 0; i < limited.length; i++) {
      if (i > 0 && i.isEven) buf.write(' ');
      buf.write(limited[i]);
    }
    return buf.toString();
  }
}
