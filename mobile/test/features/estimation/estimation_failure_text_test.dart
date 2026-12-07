import 'package:car_damage_app/core/error/failures.dart';
import 'package:car_damage_app/features/estimation/presentation/widgets/estimation_failure_text.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final fr = lookupAppLocalizations(const Locale('fr'));
  final ar = lookupAppLocalizations(const Locale('ar'));

  test('chaque refus de photo a son message', () {
    expect(estimationFailureMessage(const ValidationFailure(['image_too_large']), fr), fr.errorImageTooLarge);
    expect(estimationFailureMessage(const ValidationFailure(['image_type']), fr), fr.errorImageType);
    expect(estimationFailureMessage(const ValidationFailure(['image_unreadable']), fr), fr.errorImageUnreadable);
    expect(estimationFailureMessage(const ValidationFailure(['no_part_detected']), ar), ar.errorNoPartDetected);
  });

  test('autres erreurs : message générique', () {
    expect(estimationFailureMessage(const ValidationFailure(['inconnu']), fr), fr.errorValidation);
    expect(estimationFailureMessage(const NetworkFailure(), fr), fr.errorNetwork);
  });
}
