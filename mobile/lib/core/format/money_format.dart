import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';

/// Formate un montant en dirhams selon la langue : « 2 500 DH »,
/// « 2,500 درهم », « MAD 2,500 ». Jamais de montant écrit à la main.
String formatMad(BuildContext context, double amount) {
  final locale = Localizations.localeOf(context).languageCode;
  final number = NumberFormat.decimalPattern(locale)..maximumFractionDigits = 0;
  return AppLocalizations.of(context)!.amountMad(number.format(amount));
}

/// Pourcentage localisé (0.87 → « 87 % »).
String formatPercent(BuildContext context, double ratio) {
  final locale = Localizations.localeOf(context).languageCode;
  return NumberFormat.percentPattern(locale).format(ratio);
}

/// Date courte localisée (« 5 déc. 2026 »).
/// Au Maroc, l'arabe s'écrit avec les chiffres latins (comme les montants) :
/// on désactive donc les chiffres arabes-orientaux (٢٠٢٦) pour la date.
String formatShortDate(BuildContext context, DateTime date) {
  final locale = Localizations.localeOf(context).languageCode;
  return (DateFormat.yMMMd(locale)..useNativeDigits = false).format(date);
}

/// Distance localisée à une décimale (1.2 → « 1,2 » en français).
String formatKm(BuildContext context, double km) {
  final locale = Localizations.localeOf(context).languageCode;
  final number = NumberFormat.decimalPattern(locale)
    ..minimumFractionDigits = 1
    ..maximumFractionDigits = 1;
  return AppLocalizations.of(context)!.garageDistance(number.format(km));
}
