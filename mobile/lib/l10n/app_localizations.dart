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
  /// **'MaScan'**
  String get appBrand;

  /// No description provided for @menuLanguage.
  ///
  /// In fr, this message translates to:
  /// **'LANGUE'**
  String get menuLanguage;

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
  /// **'Créer mon compte'**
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
  /// **'Adresse email invalide (ex. nom@domaine.ma)'**
  String get errorEmailInvalid;

  /// No description provided for @errorPasswordMin.
  ///
  /// In fr, this message translates to:
  /// **'8 caractères minimum'**
  String get errorPasswordMin;

  /// No description provided for @errorRequired.
  ///
  /// In fr, this message translates to:
  /// **'Requis'**
  String get errorRequired;

  /// No description provided for @errorPhoneInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Numéro marocain invalide (ex. 06 12 34 56 78)'**
  String get errorPhoneInvalid;

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'MaScan'**
  String get appTitle;

  /// No description provided for @actionBack.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get actionBack;

  /// No description provided for @actionRetry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get actionRetry;

  /// No description provided for @actionRefresh.
  ///
  /// In fr, this message translates to:
  /// **'Actualiser'**
  String get actionRefresh;

  /// No description provided for @actionClear.
  ///
  /// In fr, this message translates to:
  /// **'Effacer la conversation'**
  String get actionClear;

  /// No description provided for @actionLogout.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get actionLogout;

  /// No description provided for @errorNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Serveur injoignable. Vérifiez votre connexion.'**
  String get errorNetwork;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In fr, this message translates to:
  /// **'Email ou mot de passe incorrect'**
  String get errorInvalidCredentials;

  /// No description provided for @errorSessionExpired.
  ///
  /// In fr, this message translates to:
  /// **'Votre session a expiré. Reconnectez-vous.'**
  String get errorSessionExpired;

  /// No description provided for @errorEmailTaken.
  ///
  /// In fr, this message translates to:
  /// **'Cette adresse est déjà utilisée'**
  String get errorEmailTaken;

  /// No description provided for @errorValidation.
  ///
  /// In fr, this message translates to:
  /// **'Certaines informations sont invalides'**
  String get errorValidation;

  /// No description provided for @errorNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Élément introuvable'**
  String get errorNotFound;

  /// No description provided for @errorServer.
  ///
  /// In fr, this message translates to:
  /// **'Le serveur rencontre un problème. Réessayez plus tard.'**
  String get errorServer;

  /// No description provided for @errorUnknown.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur inattendue est survenue'**
  String get errorUnknown;

  /// No description provided for @errorLimitReached.
  ///
  /// In fr, this message translates to:
  /// **'Limite de messages atteinte pour aujourd\'hui. Réessayez demain.'**
  String get errorLimitReached;

  /// No description provided for @amountMad.
  ///
  /// In fr, this message translates to:
  /// **'{amount} DH'**
  String amountMad(String amount);

  /// No description provided for @estimationTakePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Prendre une photo'**
  String get estimationTakePhoto;

  /// No description provided for @estimationNewParts.
  ///
  /// In fr, this message translates to:
  /// **'Pièces neuves'**
  String get estimationNewParts;

  /// No description provided for @estimationUsedParts.
  ///
  /// In fr, this message translates to:
  /// **'Bonne occasion'**
  String get estimationUsedParts;

  /// No description provided for @estimationDamages.
  ///
  /// In fr, this message translates to:
  /// **'Dégâts détectés'**
  String get estimationDamages;

  /// No description provided for @estimationNoDamage.
  ///
  /// In fr, this message translates to:
  /// **'Aucun dégât détecté sur cette photo.'**
  String get estimationNoDamage;

  /// No description provided for @severityLight.
  ///
  /// In fr, this message translates to:
  /// **'Léger'**
  String get severityLight;

  /// No description provided for @severityModerate.
  ///
  /// In fr, this message translates to:
  /// **'Modéré'**
  String get severityModerate;

  /// No description provided for @severitySevere.
  ///
  /// In fr, this message translates to:
  /// **'Important'**
  String get severitySevere;

  /// No description provided for @historySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos estimations précédentes'**
  String get historySubtitle;

  /// No description provided for @historyEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune estimation pour l\'instant. Prenez une photo pour commencer.'**
  String get historyEmpty;

  /// No description provided for @historyDetail.
  ///
  /// In fr, this message translates to:
  /// **'Détail de l\'estimation'**
  String get historyDetail;

  /// No description provided for @chatTitle.
  ///
  /// In fr, this message translates to:
  /// **'Assistant'**
  String get chatTitle;

  /// No description provided for @chatSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre expert carrosserie'**
  String get chatSubtitle;

  /// No description provided for @chatEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Posez vos questions sur la carrosserie et le prix des pièces au Maroc.'**
  String get chatEmpty;

  /// No description provided for @chatHint.
  ///
  /// In fr, this message translates to:
  /// **'Posez votre question…'**
  String get chatHint;

  /// No description provided for @chatSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get chatSend;

  /// Séparateur entre les éléments d'une liste en ligne (virgule arabe ، en arabe)
  ///
  /// In fr, this message translates to:
  /// **', '**
  String get listSeparator;

  /// No description provided for @historyPartsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune pièce} =1{1 pièce endommagée} other{{count} pièces endommagées}}'**
  String historyPartsCount(int count);

  /// No description provided for @authEyebrowLogin.
  ///
  /// In fr, this message translates to:
  /// **'ESPACE CLIENT'**
  String get authEyebrowLogin;

  /// No description provided for @authEyebrowRegister.
  ///
  /// In fr, this message translates to:
  /// **'CRÉER UN COMPTE'**
  String get authEyebrowRegister;

  /// No description provided for @loginForgotPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get loginForgotPassword;

  /// No description provided for @fieldPhone.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de mobile'**
  String get fieldPhone;

  /// No description provided for @errorPasswordMismatch.
  ///
  /// In fr, this message translates to:
  /// **'Les mots de passe ne correspondent pas'**
  String get errorPasswordMismatch;

  /// No description provided for @errorNameShort.
  ///
  /// In fr, this message translates to:
  /// **'Au moins 2 lettres'**
  String get errorNameShort;

  /// No description provided for @errorTermsRequired.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez accepter les conditions d\'utilisation'**
  String get errorTermsRequired;

  /// No description provided for @registerTermsPrefix.
  ///
  /// In fr, this message translates to:
  /// **'J\'accepte les '**
  String get registerTermsPrefix;

  /// No description provided for @registerTermsLink.
  ///
  /// In fr, this message translates to:
  /// **'conditions d\'utilisation'**
  String get registerTermsLink;

  /// No description provided for @passwordStrengthWeak.
  ///
  /// In fr, this message translates to:
  /// **'Faible'**
  String get passwordStrengthWeak;

  /// No description provided for @passwordStrengthFair.
  ///
  /// In fr, this message translates to:
  /// **'Moyen'**
  String get passwordStrengthFair;

  /// No description provided for @passwordStrengthGood.
  ///
  /// In fr, this message translates to:
  /// **'Bon'**
  String get passwordStrengthGood;

  /// No description provided for @passwordStrengthStrong.
  ///
  /// In fr, this message translates to:
  /// **'Excellent'**
  String get passwordStrengthStrong;

  /// No description provided for @passwordStrengthLabel.
  ///
  /// In fr, this message translates to:
  /// **'Robustesse : {level}'**
  String passwordStrengthLabel(String level);

  /// No description provided for @actionShowPassword.
  ///
  /// In fr, this message translates to:
  /// **'Afficher le mot de passe'**
  String get actionShowPassword;

  /// No description provided for @actionHidePassword.
  ///
  /// In fr, this message translates to:
  /// **'Masquer le mot de passe'**
  String get actionHidePassword;

  /// No description provided for @homeGallery.
  ///
  /// In fr, this message translates to:
  /// **'Galerie'**
  String get homeGallery;

  /// No description provided for @resultTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre estimation'**
  String get resultTitle;

  /// No description provided for @resultTotalLabel.
  ///
  /// In fr, this message translates to:
  /// **'Total estimé'**
  String get resultTotalLabel;

  /// No description provided for @resultNewPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle photo'**
  String get resultNewPhoto;

  /// No description provided for @settingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get settingsTitle;

  /// No description provided for @chatSuggest1.
  ///
  /// In fr, this message translates to:
  /// **'Neuf ou occasion : que choisir ?'**
  String get chatSuggest1;

  /// No description provided for @chatSuggest2.
  ///
  /// In fr, this message translates to:
  /// **'Combien de jours dure la réparation ?'**
  String get chatSuggest2;

  /// No description provided for @chatSuggest3.
  ///
  /// In fr, this message translates to:
  /// **'Comment éviter les mauvaises surprises au garage ?'**
  String get chatSuggest3;

  /// No description provided for @chatTyping.
  ///
  /// In fr, this message translates to:
  /// **'L\'expert écrit…'**
  String get chatTyping;

  /// No description provided for @errorEmailTooLong.
  ///
  /// In fr, this message translates to:
  /// **'Adresse email trop longue (254 caractères max.)'**
  String get errorEmailTooLong;

  /// No description provided for @errorPasswordMax.
  ///
  /// In fr, this message translates to:
  /// **'64 caractères maximum'**
  String get errorPasswordMax;

  /// No description provided for @errorPasswordCommon.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe trop courant, choisissez-en un autre'**
  String get errorPasswordCommon;

  /// No description provided for @errorPasswordEdgeSpaces.
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe ne doit pas commencer ni finir par un espace'**
  String get errorPasswordEdgeSpaces;

  /// No description provided for @errorNameLong.
  ///
  /// In fr, this message translates to:
  /// **'50 caractères maximum'**
  String get errorNameLong;

  /// No description provided for @errorNameChars.
  ///
  /// In fr, this message translates to:
  /// **'Lettres, espaces, tiret et apostrophe uniquement'**
  String get errorNameChars;

  /// No description provided for @errorOtpInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Le code contient 6 chiffres'**
  String get errorOtpInvalid;

  /// No description provided for @fieldOtp.
  ///
  /// In fr, this message translates to:
  /// **'Code de vérification'**
  String get fieldOtp;

  /// No description provided for @errorImageTooLarge.
  ///
  /// In fr, this message translates to:
  /// **'Photo trop lourde (10 Mo maximum).'**
  String get errorImageTooLarge;

  /// No description provided for @errorImageType.
  ///
  /// In fr, this message translates to:
  /// **'Format non accepté : envoyez une photo JPEG, PNG ou WebP.'**
  String get errorImageType;

  /// No description provided for @errorImageUnreadable.
  ///
  /// In fr, this message translates to:
  /// **'Cette image est illisible ou abîmée. Reprenez la photo.'**
  String get errorImageUnreadable;

  /// No description provided for @errorNoPartDetected.
  ///
  /// In fr, this message translates to:
  /// **'L\'IA n\'est pas sûre de ce qu\'elle voit. Reprenez la photo en cadrant bien la zone abîmée.'**
  String get errorNoPartDetected;

  /// No description provided for @introTitle.
  ///
  /// In fr, this message translates to:
  /// **'Le bon prix, le bon garage'**
  String get introTitle;

  /// No description provided for @introScanDone.
  ///
  /// In fr, this message translates to:
  /// **'Scan terminé'**
  String get introScanDone;

  /// No description provided for @introStart.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get introStart;

  /// No description provided for @welcomeBadge.
  ///
  /// In fr, this message translates to:
  /// **'Garagistes vérifiés près de chez vous'**
  String get welcomeBadge;

  /// No description provided for @welcomeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Entre de bonnes mains, dès la première photo'**
  String get welcomeTitle;

  /// No description provided for @welcomeCreateAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get welcomeCreateAccount;

  /// No description provided for @welcomeLogin.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get welcomeLogin;

  /// No description provided for @welcomeTryGuest.
  ///
  /// In fr, this message translates to:
  /// **'Essayer sans compte'**
  String get welcomeTryGuest;

  /// No description provided for @guestNotice.
  ///
  /// In fr, this message translates to:
  /// **'Un compte gratuit sera demandé pour recevoir l\'estimation'**
  String get guestNotice;

  /// No description provided for @verifyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez votre boîte mail'**
  String get verifyTitle;

  /// No description provided for @verifyBody.
  ///
  /// In fr, this message translates to:
  /// **'Nous avons envoyé un lien de confirmation à'**
  String get verifyBody;

  /// No description provided for @verifyChangeAddress.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l\'adresse'**
  String get verifyChangeAddress;

  /// No description provided for @verifyOpenMailbox.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir ma messagerie'**
  String get verifyOpenMailbox;

  /// No description provided for @verifyResendIn.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer le lien dans {time}'**
  String verifyResendIn(String time);

  /// No description provided for @verifyResend.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer le lien'**
  String get verifyResend;

  /// No description provided for @navHome.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get navHome;

  /// No description provided for @navScans.
  ///
  /// In fr, this message translates to:
  /// **'Mes scans'**
  String get navScans;

  /// No description provided for @navGarages.
  ///
  /// In fr, this message translates to:
  /// **'Garagistes'**
  String get navGarages;

  /// No description provided for @navAssistant.
  ///
  /// In fr, this message translates to:
  /// **'Assistant'**
  String get navAssistant;

  /// No description provided for @homeHello.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour {name}'**
  String homeHello(String name);

  /// No description provided for @homeHelloAnon.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour'**
  String get homeHelloAnon;

  /// No description provided for @homeQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Que s\'est-il passé ?'**
  String get homeQuestion;

  /// No description provided for @homeScanTitle.
  ///
  /// In fr, this message translates to:
  /// **'Photographiez le dégât, l\'IA estime la réparation.'**
  String get homeScanTitle;

  /// No description provided for @homeScan.
  ///
  /// In fr, this message translates to:
  /// **'Scanner'**
  String get homeScan;

  /// No description provided for @homeNearbyGarages.
  ///
  /// In fr, this message translates to:
  /// **'Garagistes ouverts près de vous'**
  String get homeNearbyGarages;

  /// No description provided for @garageOpen.
  ///
  /// In fr, this message translates to:
  /// **'Ouvert'**
  String get garageOpen;

  /// No description provided for @garageClosed.
  ///
  /// In fr, this message translates to:
  /// **'Fermé'**
  String get garageClosed;

  /// No description provided for @garageDistance.
  ///
  /// In fr, this message translates to:
  /// **'{km} km'**
  String garageDistance(String km);

  /// No description provided for @scanPhotoCount.
  ///
  /// In fr, this message translates to:
  /// **'Photo {current} sur {total}'**
  String scanPhotoCount(int current, int total);

  /// No description provided for @scanHint.
  ///
  /// In fr, this message translates to:
  /// **'Cadrez la zone endommagée entre les coins'**
  String get scanHint;

  /// No description provided for @scanLight.
  ///
  /// In fr, this message translates to:
  /// **'Lumière'**
  String get scanLight;

  /// No description provided for @scanLightGood.
  ///
  /// In fr, this message translates to:
  /// **'Bonne'**
  String get scanLightGood;

  /// No description provided for @scanLightLow.
  ///
  /// In fr, this message translates to:
  /// **'Trop sombre'**
  String get scanLightLow;

  /// No description provided for @scanLightTip.
  ///
  /// In fr, this message translates to:
  /// **'Plein jour'**
  String get scanLightTip;

  /// No description provided for @scanDistance.
  ///
  /// In fr, this message translates to:
  /// **'Distance'**
  String get scanDistance;

  /// No description provided for @scanDistanceTip.
  ///
  /// In fr, this message translates to:
  /// **'Environ 1 m'**
  String get scanDistanceTip;

  /// No description provided for @scanSharpness.
  ///
  /// In fr, this message translates to:
  /// **'Netteté'**
  String get scanSharpness;

  /// No description provided for @scanSharpnessTip.
  ///
  /// In fr, this message translates to:
  /// **'Restez stable'**
  String get scanSharpnessTip;

  /// No description provided for @scanShutter.
  ///
  /// In fr, this message translates to:
  /// **'Prendre la photo'**
  String get scanShutter;

  /// No description provided for @scanUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Caméra indisponible. Importez une photo depuis la galerie.'**
  String get scanUnavailable;

  /// No description provided for @guestSheetTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créez votre compte gratuit'**
  String get guestSheetTitle;

  /// No description provided for @analysisTitle.
  ///
  /// In fr, this message translates to:
  /// **'Analyse en cours'**
  String get analysisTitle;

  /// No description provided for @analysisStep1.
  ///
  /// In fr, this message translates to:
  /// **'Photos vérifiées'**
  String get analysisStep1;

  /// No description provided for @analysisStep2.
  ///
  /// In fr, this message translates to:
  /// **'Zones abîmées repérées'**
  String get analysisStep2;

  /// No description provided for @analysisStep3.
  ///
  /// In fr, this message translates to:
  /// **'Comparaison avec les prix du marché'**
  String get analysisStep3;

  /// No description provided for @analysisReady.
  ///
  /// In fr, this message translates to:
  /// **'Estimation prête'**
  String get analysisReady;

  /// No description provided for @resultQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Une question'**
  String get resultQuestion;

  /// No description provided for @resultDisclaimer.
  ///
  /// In fr, this message translates to:
  /// **'Estimation indicative, le devis du garagiste reste la référence.'**
  String get resultDisclaimer;

  /// No description provided for @overallLight.
  ///
  /// In fr, this message translates to:
  /// **'Dégâts légers'**
  String get overallLight;

  /// No description provided for @overallModerate.
  ///
  /// In fr, this message translates to:
  /// **'Dégâts modérés'**
  String get overallModerate;

  /// No description provided for @overallSevere.
  ///
  /// In fr, this message translates to:
  /// **'Dégâts importants'**
  String get overallSevere;

  /// No description provided for @garagesOpenCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun garage ouvert} =1{1 garage ouvert} other{{count} garages ouverts}}'**
  String garagesOpenCount(int count);

  /// No description provided for @garageClosesAt.
  ///
  /// In fr, this message translates to:
  /// **'Ferme à {time}'**
  String garageClosesAt(String time);

  /// No description provided for @garageCall.
  ///
  /// In fr, this message translates to:
  /// **'Appeler'**
  String get garageCall;

  /// No description provided for @garageDirections.
  ///
  /// In fr, this message translates to:
  /// **'Itinéraire'**
  String get garageDirections;

  /// No description provided for @garageNearest.
  ///
  /// In fr, this message translates to:
  /// **'Le plus proche'**
  String get garageNearest;

  /// No description provided for @garageSpecBodywork.
  ///
  /// In fr, this message translates to:
  /// **'Carrosserie'**
  String get garageSpecBodywork;

  /// No description provided for @garageSpecMechanics.
  ///
  /// In fr, this message translates to:
  /// **'Mécanique'**
  String get garageSpecMechanics;

  /// No description provided for @garageSpecPaint.
  ///
  /// In fr, this message translates to:
  /// **'Peinture'**
  String get garageSpecPaint;

  /// No description provided for @garageHours.
  ///
  /// In fr, this message translates to:
  /// **'Horaires'**
  String get garageHours;

  /// No description provided for @garageWeekdays.
  ///
  /// In fr, this message translates to:
  /// **'Lundi – samedi'**
  String get garageWeekdays;

  /// No description provided for @garageSunday.
  ///
  /// In fr, this message translates to:
  /// **'Dimanche'**
  String get garageSunday;

  /// No description provided for @garageSendTip.
  ///
  /// In fr, this message translates to:
  /// **'Envoyez votre estimation au garage avant de venir.'**
  String get garageSendTip;

  /// No description provided for @chatLastEstimation.
  ///
  /// In fr, this message translates to:
  /// **'Votre dernière estimation'**
  String get chatLastEstimation;

  /// No description provided for @chatMic.
  ///
  /// In fr, this message translates to:
  /// **'Message vocal'**
  String get chatMic;

  /// No description provided for @chatMicSoon.
  ///
  /// In fr, this message translates to:
  /// **'Le micro arrive bientôt.'**
  String get chatMicSoon;

  /// No description provided for @reportOpen.
  ///
  /// In fr, this message translates to:
  /// **'Ce n\'est pas correct ?'**
  String get reportOpen;

  /// No description provided for @reportTitle.
  ///
  /// In fr, this message translates to:
  /// **'Qu\'est-ce qui ne va pas ?'**
  String get reportTitle;

  /// No description provided for @reportFalseDamage.
  ///
  /// In fr, this message translates to:
  /// **'Ce dégât n\'existe pas'**
  String get reportFalseDamage;

  /// No description provided for @reportMissingDamage.
  ///
  /// In fr, this message translates to:
  /// **'Il manque un dégât'**
  String get reportMissingDamage;

  /// No description provided for @reportWrongPart.
  ///
  /// In fr, this message translates to:
  /// **'Mauvaise pièce'**
  String get reportWrongPart;

  /// No description provided for @reportTapHint.
  ///
  /// In fr, this message translates to:
  /// **'Touchez la photo pour montrer le dégât oublié (5 points au maximum).'**
  String get reportTapHint;

  /// No description provided for @reportComment.
  ///
  /// In fr, this message translates to:
  /// **'Commentaire (facultatif)'**
  String get reportComment;

  /// No description provided for @reportConsent.
  ///
  /// In fr, this message translates to:
  /// **'J\'accepte que ma photo serve à améliorer MaScan'**
  String get reportConsent;

  /// No description provided for @reportSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get reportSend;

  /// No description provided for @reportThanks.
  ///
  /// In fr, this message translates to:
  /// **'Merci, votre signalement a été envoyé.'**
  String get reportThanks;

  /// No description provided for @reportAlreadySent.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez déjà signalé cette estimation.'**
  String get reportAlreadySent;

  /// No description provided for @authContinueWithGoogle.
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec Google'**
  String get authContinueWithGoogle;

  /// No description provided for @loginForgotNeedEmail.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez d\'abord votre adresse e-mail, puis touchez « Mot de passe oublié ? ».'**
  String get loginForgotNeedEmail;

  /// No description provided for @loginForgotSent.
  ///
  /// In fr, this message translates to:
  /// **'Si un compte existe pour {email}, un lien pour changer le mot de passe vient d\'y être envoyé.'**
  String loginForgotSent(String email);

  /// No description provided for @verifyResent.
  ///
  /// In fr, this message translates to:
  /// **'Un nouveau lien de confirmation vient d\'être envoyé.'**
  String get verifyResent;

  /// No description provided for @errorTooManyAttempts.
  ///
  /// In fr, this message translates to:
  /// **'Trop de tentatives. Réessayez dans quelques minutes.'**
  String get errorTooManyAttempts;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer mon compte'**
  String get settingsDeleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer votre compte ?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In fr, this message translates to:
  /// **'Vos estimations, vos photos et votre compte seront effacés définitivement. Cette action est irréversible.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer définitivement'**
  String get deleteAccountConfirm;

  /// No description provided for @actionCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get actionCancel;

  /// No description provided for @errorRecentLogin.
  ///
  /// In fr, this message translates to:
  /// **'Par sécurité, déconnectez-vous, reconnectez-vous, puis supprimez à nouveau votre compte.'**
  String get errorRecentLogin;

  /// No description provided for @settingsCredits.
  ///
  /// In fr, this message translates to:
  /// **'Crédits et licences'**
  String get settingsCredits;

  /// No description provided for @creditsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Crédits'**
  String get creditsTitle;

  /// No description provided for @creditsIntro.
  ///
  /// In fr, this message translates to:
  /// **'MaScan remercie les auteurs des images et des polices utilisées. Touchez une ligne pour ouvrir la source.'**
  String get creditsIntro;

  /// No description provided for @creditsDatasets.
  ///
  /// In fr, this message translates to:
  /// **'Images d\'entraînement de l\'IA'**
  String get creditsDatasets;

  /// No description provided for @creditsPhotos.
  ///
  /// In fr, this message translates to:
  /// **'Photos de voitures intactes'**
  String get creditsPhotos;

  /// No description provided for @creditsFonts.
  ///
  /// In fr, this message translates to:
  /// **'Polices'**
  String get creditsFonts;

  /// No description provided for @creditsSoftware.
  ///
  /// In fr, this message translates to:
  /// **'Licences des logiciels libres'**
  String get creditsSoftware;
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
