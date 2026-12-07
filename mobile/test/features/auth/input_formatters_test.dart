import 'package:car_damage_app/features/auth/domain/validation/auth_validators.dart';
import 'package:car_damage_app/features/auth/presentation/widgets/auth_input_formatters.dart';
import 'package:car_damage_app/features/auth/presentation/widgets/otp_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:car_damage_app/core/design_system/app_theme.dart';

/// Applique une chaîne de filtres comme le ferait le champ à une frappe.
String _type(List<TextInputFormatter> fs, String before, String after) {
  var old = TextEditingValue(text: before, selection: TextSelection.collapsed(offset: before.length));
  var next = TextEditingValue(text: after, selection: TextSelection.collapsed(offset: after.length));
  for (final f in fs) {
    next = f.formatEditUpdate(old, next);
  }
  return next.text;
}

void main() {
  group('téléphone', () {
    final f = AuthInputFormatters.phone;
    test('mise en forme', () => expect(_type(f, '06 12', '06 123'), '06 12 3'));
    test('le 0 national reste affiché', () => expect(_type(f, '', '0'), '0'));
    test('taper 6 ajoute le 0', () => expect(_type(f, '', '6'), '06'));
    test('0 puis 6', () => expect(_type(f, '0', '06'), '06'));
    test('premier chiffre 8 refusé', () => expect(_type(f, '', '8'), ''));
    test('0 puis 8 refusé', () => expect(_type(f, '0', '08'), '0'));
    test('lettres ignorées', () => expect(_type(f, '06', '06a'), '06'));
    test('impossible de dépasser 10 chiffres', () {
      expect(_type(f, '06 12 34 56 78', '06 12 34 56 789'), '06 12 34 56 78');
    });
    test('collage +212', () => expect(_type(f, '', '+212 612345678'), '06 12 34 56 78'));
    test('collage 06…', () => expect(_type(f, '', '0612345678'), '06 12 34 56 78'));
    test('effacer un espace efface le chiffre', () => expect(_type(f, '06 12', '0612'), '06 1'));
    test('effacer le 6 laisse le 0', () => expect(_type(f, '06', '0'), '0'));
  });

  group('code OTP', () {
    final f = AuthInputFormatters.otp;
    test('chiffres seulement', () => expect(_type(f, '', '12a3'), '123'));
    test('bloqué à 6', () => expect(_type(f, '123456', '1234567'), '123456'));
    test('collage d’un SMS', () => expect(_type(f, '', 'Votre code : 123 456'), '123456'));
  });

  group('nom', () {
    final f = AuthInputFormatters.name;
    test('chiffre refusé', () => expect(_type(f, 'Ali', 'Ali2'), 'Ali'));
    test('arabe accepté', () => expect(_type(f, '', 'محمد'), 'محمد'));
    test('double espace refusé', () => expect(_type(f, 'Ali ', 'Ali  '), 'Ali '));
    test('collage corrigé, pas rejeté', () => expect(_type(f, '', 'Ali2  Ben'), 'Ali Ben'));
    test('espace en tête retiré', () => expect(_type(f, '', ' Ali'), 'Ali'));
    test('50 max', () => expect(_type(f, 'a' * 50, 'a' * 51).length, AuthValidators.nameMaxLength));
  });

  group('email', () {
    final f = AuthInputFormatters.email;
    test('espace refusé', () => expect(_type(f, 'ali', 'ali '), 'ali'));
    test('254 max', () => expect(_type(f, '', 'a' * 300).length, AuthValidators.emailMaxLength));
  });

  test('mot de passe : 64 max', () {
    expect(_type(AuthInputFormatters.password, '', 'a' * 80).length, AuthValidators.passwordMaxLength);
  });

  testWidgets('OtpField : clavier numérique, bloqué à 6 chiffres', (tester) async {
    final ctrl = TextEditingController();
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: OtpField(controller: ctrl, label: 'Code', validator: (_) => null),
      ),
    ));
    await tester.enterText(find.byType(TextField), '12a34567');
    expect(ctrl.text, '123456');
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.keyboardType, TextInputType.number);
    expect(field.autofillHints, contains(AutofillHints.oneTimeCode));
  });
}
