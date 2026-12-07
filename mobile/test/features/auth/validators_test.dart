import 'package:car_damage_app/features/auth/domain/validation/auth_field_error.dart';
import 'package:car_damage_app/features/auth/domain/validation/auth_validators.dart';
import 'package:car_damage_app/features/auth/domain/validation/moroccan_phone.dart';
import 'package:car_damage_app/features/auth/domain/validation/password_strength.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('email', () {
    for (final ok in [' ali@site.ma ', 'Ali.Ben@Gmail.COM', 'a+tag@sub.domaine.co', "o'neil@x.org"]) {
      test('valide : $ok', () => expect(AuthValidators.email(ok), isNull));
    }
    test('vide', () => expect(AuthValidators.email('  '), AuthFieldError.required));
    for (final bad in [
      'ali', 'ali@', 'ali@site', 'a li@site.ma', '@site.ma', 'ali@site.m',
      '.ali@site.ma', 'ali.@site.ma', 'a..li@site.ma', 'ali@-site.ma', 'ali@site-.ma',
      'ali@site..ma', 'ali@@site.ma', 'ali@site.ma.', 'ali@site.123',
    ]) {
      test('invalide : $bad', () => expect(AuthValidators.email(bad), AuthFieldError.emailInvalid));
    }
    test('partie locale > 64', () {
      expect(AuthValidators.email('${'a' * 65}@site.ma'), AuthFieldError.emailInvalid);
      expect(AuthValidators.email('${'a' * 64}@site.ma'), isNull);
    });
    test('plus de 254 caractères', () {
      final long = '${'a' * 60}@${'b' * 60}.${'c' * 60}.${'d' * 60}.${'e' * 20}.ma';
      expect(long.length, greaterThan(254));
      expect(AuthValidators.email(long), AuthFieldError.emailTooLong);
    });
    test('normalisation', () => expect(AuthValidators.normalizeEmail('  Ali@Site.MA '), 'ali@site.ma'));
  });

  group('nom complet', () {
    test('vide', () => expect(AuthValidators.name('  '), AuthFieldError.required));
    test('trop court', () {
      expect(AuthValidators.name('A'), AuthFieldError.nameTooShort);
      expect(AuthValidators.name("A'"), AuthFieldError.nameTooShort); // 1 seule lettre
    });
    for (final ok in ['Ali', 'Jean-Pierre', "O'Brien", 'Hélène Dubois', 'محمد العلوي', 'Zoë  Aït  Ali']) {
      test('valide : $ok', () => expect(AuthValidators.name(ok), isNull));
    }
    for (final bad in ['Ali2', 'Ali_B', 'ali@x', 'Ali 😀', 'R2D2']) {
      test('refusé : $bad', () => expect(AuthValidators.name(bad), AuthFieldError.nameInvalidChars));
    }
    test('trop long', () => expect(AuthValidators.name('a' * 51), AuthFieldError.nameTooLong));
    test('50 caractères ok', () => expect(AuthValidators.name('a' * 50), isNull));
    test('espaces normalisés', () => expect(AuthValidators.normalizeName('  Ali   Ben  '), 'Ali Ben'));
  });

  group('mot de passe (inscription)', () {
    test('vide', () => expect(AuthValidators.password(''), AuthFieldError.required));
    test('trop court', () => expect(AuthValidators.password('abc1234'), AuthFieldError.passwordTooShort));
    test('8 caractères suffisent', () => expect(AuthValidators.password('abcdefg1'), isNull));
    test('lettres seules ou chiffres seuls permis', () {
      expect(AuthValidators.password('tigrebleu'), isNull);
      expect(AuthValidators.password('93710582'), isNull);
    });
    test('mot de passe trop courant refusé, majuscules ou non', () {
      expect(AuthValidators.password('123456789'), AuthFieldError.passwordCommon);
      expect(AuthValidators.password('Azerty123'), AuthFieldError.passwordCommon);
      expect(AuthValidators.password('motdepasse'), AuthFieldError.passwordCommon);
    });
    test('espaces aux bords', () {
      expect(AuthValidators.password(' abcdefg1'), AuthFieldError.passwordEdgeSpaces);
      expect(AuthValidators.password('abcdefg1 '), AuthFieldError.passwordEdgeSpaces);
      expect(AuthValidators.password('abc defg1'), isNull); // espace au milieu : permis
    });
    test('64 max', () {
      expect(AuthValidators.password('a1${'b' * 62}'), isNull);
      expect(AuthValidators.password('a1${'b' * 63}'), AuthFieldError.passwordTooLong);
    });
    test('72 octets max (bcrypt) : 40 lettres arabes refusées', () {
      expect(AuthValidators.password('${'ب' * 40}1'), AuthFieldError.passwordTooLong);
    });
    test('connexion : seulement non vide', () {
      expect(AuthValidators.loginPassword(''), AuthFieldError.required);
      expect(AuthValidators.loginPassword('123456'), isNull);
    });
    test('confirmation', () {
      expect(AuthValidators.confirmPassword('', 'x'), AuthFieldError.required);
      expect(AuthValidators.confirmPassword('abcdefg1', 'abcdefg2'), AuthFieldError.passwordMismatch);
      expect(AuthValidators.confirmPassword('abcdefg1', 'abcdefg1'), isNull);
    });
  });

  group('code de vérification (OTP)', () {
    test('6 chiffres', () => expect(AuthValidators.otp('123456'), isNull));
    test('vide', () => expect(AuthValidators.otp(''), AuthFieldError.required));
    for (final bad in ['12345', '1234567', '12a456', '12 345']) {
      test('refusé : $bad', () => expect(AuthValidators.otp(bad), AuthFieldError.otpInvalid));
    }
  });

  test('CGU', () {
    expect(AuthValidators.terms(false), AuthFieldError.termsRequired);
    expect(AuthValidators.terms(true), isNull);
  });

  test('codes partagés avec le serveur', () {
    expect(AuthFieldError.fromCode('email_invalid'), AuthFieldError.emailInvalid);
    expect(AuthFieldError.fromCode('password_common'), AuthFieldError.passwordCommon);
    expect(AuthFieldError.fromCode('inconnu'), isNull);
    expect(AuthFieldError.values.map((e) => e.code).toSet().length, AuthFieldError.values.length);
  });

  group('téléphone marocain', () {
    test('formats acceptés', () {
      expect(MoroccanPhone.normalize('6 12 34 56 78'), '612345678');
      expect(MoroccanPhone.normalize('0612345678'), '612345678');
      expect(MoroccanPhone.normalize('+212 712345678'), '712345678');
      expect(MoroccanPhone.normalize('522123456'), '522123456');
    });
    test('envoi au format international E.164', () {
      expect(MoroccanPhone.toE164('06 12 34 56 78'), '+212612345678');
      expect(MoroccanPhone.toE164('+212 6 12 34 56 78'), '+212612345678');
      expect(MoroccanPhone.toE164('08 12 34 56 78'), isNull);
    });
    test('refusés', () {
      expect(MoroccanPhone.normalize('812345678'), isNull); // préfixe 8
      expect(MoroccanPhone.normalize('61234567'), isNull); // 8 chiffres
      expect(AuthValidators.phone('61234'), AuthFieldError.phoneInvalid);
      expect(AuthValidators.phone(''), AuthFieldError.required);
    });
    test('saisie : premier chiffre 5, 6 ou 7 sinon frappe refusée', () {
      expect(MoroccanPhone.editableDigits('6'), '6');
      expect(MoroccanPhone.editableDigits('0'), ''); // le 0 national est absorbé
      expect(MoroccanPhone.editableDigits('8'), isNull);
      expect(MoroccanPhone.editableDigits('1'), isNull);
    });
    test('saisie : bloquée à 9 chiffres (10 avec le 0)', () {
      expect(MoroccanPhone.editableDigits('06123456789'), '612345678');
      expect(MoroccanPhone.editableDigits('+212 6 12 34 56 78 9'), '612345678');
    });
    test('mise en forme au fil de la saisie', () {
      expect(MoroccanPhone.format(''), '');
      expect(MoroccanPhone.format('6'), '06');
      expect(MoroccanPhone.format('612'), '06 12');
      expect(MoroccanPhone.format('0612345678'), '06 12 34 56 78');
      expect(MoroccanPhone.format('6123456789999'), '06 12 34 56 78');
    });
  });

  group('jauge de robustesse', () {
    const e = PasswordStrengthEvaluator();
    test('vide', () => expect(e.evaluate(''), PasswordStrength.none));
    test('court', () => expect(e.evaluate('abc'), PasswordStrength.weak));
    test('7 caractères (sous le minimum)', () => expect(e.evaluate('Abcde1!'), PasswordStrength.weak));
    test('3 types', () => expect(e.evaluate('Abcdef12'), PasswordStrength.fair));
    test('long + 3 types', () => expect(e.evaluate('Abcdefgh1234'), PasswordStrength.good));
    test('long + 4 types', () => expect(e.evaluate('Abcdefgh12!\$'), PasswordStrength.strong));
    test('segments', () {
      expect(PasswordStrength.values.map((s) => s.segments), [0, 1, 2, 3, 4]);
    });
  });
}
