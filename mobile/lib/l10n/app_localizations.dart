import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr')
  ];

  /// No description provided for @appBrand.
  ///
  /// In fr, this message translates to:
  /// **'AUTOSCAN'**
  String get appBrand;

  /// No description provided for @splashEyebrow.
  ///
  /// In fr, this message translates to:
  /// **'EXPERTISE AUTOMOBILE'**
  String get splashEyebrow;

  /// No description provided for @splashTitle.
  ///
  /// In fr, this message translates to:
  /// **'Une expertise d\'exception pour votre véhicule.'**
  String get splashTitle;

  /// No description provided for @splashSub.
  ///
  /// In fr, this message translates to:
  /// **'Une évaluation rigoureuse et transparente, où que vous soyez au Maroc.'**
  String get splashSub;

  /// No description provided for @splashStart.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get splashStart;

  /// No description provided for @splashLogin.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get splashLogin;

  /// No description provided for @menuPreferences.
  ///
  /// In fr, this message translates to:
  /// **'Préférences'**
  String get menuPreferences;

  /// No description provided for @menuClose.
  ///
  /// In fr, this message translates to:
  /// **'Fermer le menu'**
  String get menuClose;

  /// No description provided for @menuLanguage.
  ///
  /// In fr, this message translates to:
  /// **'LANGUE'**
  String get menuLanguage;

  /// No description provided for @menuAppearance.
  ///
  /// In fr, this message translates to:
  /// **'APPARENCE'**
  String get menuAppearance;

  /// No description provided for @menuDark.
  ///
  /// In fr, this message translates to:
  /// **'Sombre'**
  String get menuDark;

  /// No description provided for @menuLight.
  ///
  /// In fr, this message translates to:
  /// **'Clair'**
  String get menuLight;

  /// No description provided for @langFrench.
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get langFrench;

  /// No description provided for @langArabic.
  ///
  /// In fr, this message translates to:
  /// **'العربية'**
  String get langArabic;

  /// No description provided for @langEnglish.
  ///
  /// In fr, this message translates to:
  /// **'English'**
  String get langEnglish;

  /// No description provided for @loginTitle.
  ///
  /// In fr, this message translates to:
  /// **'Connexion'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Accédez à votre espace'**
  String get loginSubtitle;

  /// No description provided for @loginButton.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get loginButton;

  /// No description provided for @loginNoAccount.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de compte ? '**
  String get loginNoAccount;

  /// No description provided for @loginSignUp.
  ///
  /// In fr, this message translates to:
  /// **'S\'inscrire'**
  String get loginSignUp;

  /// No description provided for @registerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Inscription'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Créez votre espace personnel'**
  String get registerSubtitle;

  /// No description provided for @registerButton.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get registerButton;

  /// No description provided for @registerHasAccount.
  ///
  /// In fr, this message translates to:
  /// **'Déjà un compte ? '**
  String get registerHasAccount;

  /// No description provided for @registerLoginLink.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get registerLoginLink;

  /// No description provided for @registerPasswordHint.
  ///
  /// In fr, this message translates to:
  /// **'• Minimum 6 caractères'**
  String get registerPasswordHint;

  /// No description provided for @registerTabEmail.
  ///
  /// In fr, this message translates to:
  /// **'Email'**
  String get registerTabEmail;

  /// No description provided for @registerTabPhone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone'**
  String get registerTabPhone;

  /// No description provided for @fieldEmail.
  ///
  /// In fr, this message translates to:
  /// **'Adresse email'**
  String get fieldEmail;

  /// No description provided for @fieldPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get fieldPassword;

  /// No description provided for @fieldName.
  ///
  /// In fr, this message translates to:
  /// **'Nom complet'**
  String get fieldName;

  /// No description provided for @errorEmailInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Email invalide'**
  String get errorEmailInvalid;

  /// No description provided for @errorPasswordMin.
  ///
  /// In fr, this message translates to:
  /// **'Min. 6 caractères'**
  String get errorPasswordMin;

  /// No description provided for @errorRequired.
  ///
  /// In fr, this message translates to:
  /// **'Requis'**
  String get errorRequired;

  /// No description provided for @errorPhoneInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Numéro invalide'**
  String get errorPhoneInvalid;

  /// No description provided for @navEstimation.
  ///
  /// In fr, this message translates to:
  /// **'Estimation'**
  String get navEstimation;

  /// No description provided for @navChat.
  ///
  /// In fr, this message translates to:
  /// **'Expert IA'**
  String get navChat;

  /// No description provided for @navHistory.
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get navHistory;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
