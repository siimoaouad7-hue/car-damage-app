import 'package:car_damage_app/features/auth/domain/validation/auth_field_error.dart';
import 'package:car_damage_app/features/auth/domain/validation/auth_validators.dart';
import 'package:car_damage_app/features/auth/domain/validation/moroccan_phone.dart';
import 'package:car_damage_app/features/auth/domain/validation/password_strength.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('email', () {
    test('valide', () => expect(AuthValidators.email(' ali@site.ma '), isNull));
    test('vide', () => expect(AuthValidators.email(''), AuthFieldError.required));
    for (final bad in ['ali', 'ali@', 'ali@site', 'a li@site.ma']) {
      test('invalide : $bad',
          () => expect(AuthValidators.email(bad), AuthFieldError.emailInvalid));
    }
  });

  group('mot de passe', () {
    test('trop court', () => expect(AuthValidators.password('12345'), AuthFieldError.passwordTooShort));
    test('6 caractères ok', () => expect(AuthValidators.password('123456'), isNull));
    test('confirmation différente',
        () => expect(AuthValidators.confirmPassword('abcdef', 'abcdeg'), AuthFieldError.passwordMismatch));
    test('confirmation identique', () => expect(AuthValidators.confirmPassword('abcdef', 'abcdef'), isNull));
  });

  test('nom', () {
    expect(AuthValidators.name('  '), AuthFieldError.required);
    expect(AuthValidators.name('A'), AuthFieldError.nameTooShort);
    expect(AuthValidators.name('Ali'), isNull);
  });

  test('CGU', () {
    expect(AuthValidators.terms(false), AuthFieldError.termsRequired);
    expect(AuthValidators.terms(true), isNull);
  });

  group('téléphone marocain', () {
    test('formats acceptés', () {
      expect(MoroccanPhone.normalize('6 12 34 56 78'), '612345678');
      expect(MoroccanPhone.normalize('0612345678'), '612345678');
      expect(MoroccanPhone.normalize('+212 712345678'), '712345678');
      expect(MoroccanPhone.normalize('522123456'), '522123456');
    });
    test('refusés', () {
      expect(MoroccanPhone.normalize('812345678'), isNull); // préfixe 8
      expect(MoroccanPhone.normalize('61234567'), isNull); // 8 chiffres
      expect(AuthValidators.phone('61234'), AuthFieldError.phoneInvalid);
      expect(AuthValidators.phone(''), AuthFieldError.required);
    });
    test('mise en forme au fil de la saisie', () {
      expect(MoroccanPhone.format('6'), '6');
      expect(MoroccanPhone.format('612'), '6 12');
      expect(MoroccanPhone.format('0612345678'), '6 12 34 56 78');
      expect(MoroccanPhone.format('6123456789999'), '6 12 34 56 78'); // limité à 9 chiffres
    });
  });

  group('jauge de robustesse', () {
    const e = PasswordStrengthEvaluator();
    test('vide', () => expect(e.evaluate(''), PasswordStrength.none));
    test('court', () => expect(e.evaluate('abc'), PasswordStrength.weak));
    test('6 minuscules', () => expect(e.evaluate('abcdef'), PasswordStrength.weak));
    test('3 types', () => expect(e.evaluate('Abcdef12'), PasswordStrength.fair));
    test('long + 3 types', () => expect(e.evaluate('Abcdefgh1234'), PasswordStrength.good));
    test('long + 4 types', () => expect(e.evaluate('Abcdefgh12!\$'), PasswordStrength.strong));
    test('segments', () {
      expect(PasswordStrength.values.map((s) => s.segments), [0, 1, 2, 3, 4]);
    });
  });
}
