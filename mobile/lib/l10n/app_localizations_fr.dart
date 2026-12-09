// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appBrand => 'MaScan';

  @override
  String get menuLanguage => 'LANGUE';

  @override
  String get langFrench => 'Français';

  @override
  String get langArabic => 'العربية';

  @override
  String get langEnglish => 'English';

  @override
  String get loginTitle => 'Connexion';

  @override
  String get loginSubtitle => 'Accédez à votre espace';

  @override
  String get loginButton => 'Se connecter';

  @override
  String get loginNoAccount => 'Pas encore de compte ? ';

  @override
  String get loginSignUp => 'S\'inscrire';

  @override
  String get registerTitle => 'Inscription';

  @override
  String get registerSubtitle => 'Créez votre espace personnel';

  @override
  String get registerButton => 'Créer mon compte';

  @override
  String get registerHasAccount => 'Déjà un compte ? ';

  @override
  String get registerLoginLink => 'Se connecter';

  @override
  String get registerTabEmail => 'Email';

  @override
  String get registerTabPhone => 'Téléphone';

  @override
  String get fieldEmail => 'Adresse email';

  @override
  String get fieldPassword => 'Mot de passe';

  @override
  String get fieldName => 'Nom complet';

  @override
  String get errorEmailInvalid => 'Adresse email invalide (ex. nom@domaine.ma)';

  @override
  String get errorPasswordMin => '8 caractères minimum';

  @override
  String get errorRequired => 'Requis';

  @override
  String get errorPhoneInvalid =>
      'Numéro marocain invalide (ex. 06 12 34 56 78)';

  @override
  String get appTitle => 'MaScan';

  @override
  String get actionBack => 'Retour';

  @override
  String get actionRetry => 'Réessayer';

  @override
  String get actionRefresh => 'Actualiser';

  @override
  String get actionClear => 'Effacer la conversation';

  @override
  String get actionLogout => 'Se déconnecter';

  @override
  String get errorNetwork => 'Serveur injoignable. Vérifiez votre connexion.';

  @override
  String get errorInvalidCredentials => 'Email ou mot de passe incorrect';

  @override
  String get errorSessionExpired => 'Votre session a expiré. Reconnectez-vous.';

  @override
  String get errorEmailTaken => 'Cette adresse est déjà utilisée';

  @override
  String get errorValidation => 'Certaines informations sont invalides';

  @override
  String get errorNotFound => 'Élément introuvable';

  @override
  String get errorServer =>
      'Le serveur rencontre un problème. Réessayez plus tard.';

  @override
  String get errorUnknown => 'Une erreur inattendue est survenue';

  @override
  String get errorLimitReached =>
      'Limite de messages atteinte pour aujourd\'hui. Réessayez demain.';

  @override
  String amountMad(String amount) {
    return '$amount DH';
  }

  @override
  String get estimationTakePhoto => 'Prendre une photo';

  @override
  String get estimationNewParts => 'Pièces neuves';

  @override
  String get estimationUsedParts => 'Bonne occasion';

  @override
  String get estimationDamages => 'Dégâts détectés';

  @override
  String get estimationNoDamage => 'Aucun dégât détecté sur cette photo.';

  @override
  String get severityLight => 'Léger';

  @override
  String get severityModerate => 'Modéré';

  @override
  String get severitySevere => 'Important';

  @override
  String get historySubtitle => 'Vos estimations précédentes';

  @override
  String get historyEmpty =>
      'Aucune estimation pour l\'instant. Prenez une photo pour commencer.';

  @override
  String get historyDetail => 'Détail de l\'estimation';

  @override
  String get chatTitle => 'Assistant';

  @override
  String get chatSubtitle => 'Votre expert carrosserie';

  @override
  String get chatEmpty =>
      'Posez vos questions sur la carrosserie et le prix des pièces au Maroc.';

  @override
  String get chatHint => 'Posez votre question…';

  @override
  String get chatSend => 'Envoyer';

  @override
  String get listSeparator => ', ';

  @override
  String historyPartsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pièces endommagées',
      one: '1 pièce endommagée',
      zero: 'Aucune pièce',
    );
    return '$_temp0';
  }

  @override
  String get authEyebrowLogin => 'ESPACE CLIENT';

  @override
  String get authEyebrowRegister => 'CRÉER UN COMPTE';

  @override
  String get loginForgotPassword => 'Mot de passe oublié ?';

  @override
  String get fieldPhone => 'Numéro de mobile';

  @override
  String get errorPasswordMismatch => 'Les mots de passe ne correspondent pas';

  @override
  String get errorNameShort => 'Au moins 2 lettres';

  @override
  String get errorTermsRequired =>
      'Veuillez accepter les conditions d\'utilisation';

  @override
  String get registerTermsPrefix => 'J\'accepte les ';

  @override
  String get registerTermsLink => 'conditions d\'utilisation';

  @override
  String get passwordStrengthWeak => 'Faible';

  @override
  String get passwordStrengthFair => 'Moyen';

  @override
  String get passwordStrengthGood => 'Bon';

  @override
  String get passwordStrengthStrong => 'Excellent';

  @override
  String passwordStrengthLabel(String level) {
    return 'Robustesse : $level';
  }

  @override
  String get actionShowPassword => 'Afficher le mot de passe';

  @override
  String get actionHidePassword => 'Masquer le mot de passe';

  @override
  String get homeGallery => 'Galerie';

  @override
  String get resultTitle => 'Votre estimation';

  @override
  String get resultTotalLabel => 'Total estimé';

  @override
  String get resultNewPhoto => 'Nouvelle photo';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get chatSuggest1 => 'Neuf ou occasion : que choisir ?';

  @override
  String get chatSuggest2 => 'Combien de jours dure la réparation ?';

  @override
  String get chatSuggest3 =>
      'Comment éviter les mauvaises surprises au garage ?';

  @override
  String get chatTyping => 'L\'expert écrit…';

  @override
  String get errorEmailTooLong =>
      'Adresse email trop longue (254 caractères max.)';

  @override
  String get errorPasswordMax => '64 caractères maximum';

  @override
  String get errorPasswordCommon =>
      'Mot de passe trop courant, choisissez-en un autre';

  @override
  String get errorPasswordEdgeSpaces =>
      'Le mot de passe ne doit pas commencer ni finir par un espace';

  @override
  String get errorNameLong => '50 caractères maximum';

  @override
  String get errorNameChars =>
      'Lettres, espaces, tiret et apostrophe uniquement';

  @override
  String get errorOtpInvalid => 'Le code contient 6 chiffres';

  @override
  String get fieldOtp => 'Code de vérification';

  @override
  String get errorImageTooLarge => 'Photo trop lourde (10 Mo maximum).';

  @override
  String get errorImageType =>
      'Format non accepté : envoyez une photo JPEG, PNG ou WebP.';

  @override
  String get errorImageUnreadable =>
      'Cette image est illisible ou abîmée. Reprenez la photo.';

  @override
  String get errorNoPartDetected =>
      'L\'IA n\'est pas sûre de ce qu\'elle voit. Reprenez la photo en cadrant bien la zone abîmée.';

  @override
  String get introTitle => 'Le bon prix, le bon garage';

  @override
  String get introScanDone => 'Scan terminé';

  @override
  String get introStart => 'Commencer';

  @override
  String get welcomeBadge => 'Garagistes vérifiés près de chez vous';

  @override
  String get welcomeTitle => 'Entre de bonnes mains, dès la première photo';

  @override
  String get welcomeCreateAccount => 'Créer un compte';

  @override
  String get welcomeLogin => 'Se connecter';

  @override
  String get welcomeTryGuest => 'Essayer sans compte';

  @override
  String get guestNotice =>
      'Un compte gratuit sera demandé pour recevoir l\'estimation';

  @override
  String get verifyTitle => 'Vérifiez votre boîte mail';

  @override
  String get verifyBody => 'Nous avons envoyé un lien de confirmation à';

  @override
  String get verifyChangeAddress => 'Modifier l\'adresse';

  @override
  String get verifyOpenMailbox => 'Ouvrir ma messagerie';

  @override
  String verifyResendIn(String time) {
    return 'Renvoyer le lien dans $time';
  }

  @override
  String get verifyResend => 'Renvoyer le lien';

  @override
  String get navHome => 'Accueil';

  @override
  String get navScans => 'Mes scans';

  @override
  String get navGarages => 'Garagistes';

  @override
  String get navAssistant => 'Assistant';

  @override
  String homeHello(String name) {
    return 'Bonjour $name';
  }

  @override
  String get homeHelloAnon => 'Bonjour';

  @override
  String get homeQuestion => 'Que s\'est-il passé ?';

  @override
  String get homeScanTitle =>
      'Photographiez le dégât, l\'IA estime la réparation.';

  @override
  String get homeScan => 'Scanner';

  @override
  String get homeNearbyGarages => 'Garagistes ouverts près de vous';

  @override
  String get garageOpen => 'Ouvert';

  @override
  String get garageClosed => 'Fermé';

  @override
  String garageDistance(String km) {
    return '$km km';
  }

  @override
  String scanPhotoCount(int current, int total) {
    return 'Photo $current sur $total';
  }

  @override
  String get scanHint => 'Cadrez la zone endommagée entre les coins';

  @override
  String get scanLight => 'Lumière';

  @override
  String get scanLightGood => 'Bonne';

  @override
  String get scanLightLow => 'Trop sombre';

  @override
  String get scanLightTip => 'Plein jour';

  @override
  String get scanDistance => 'Distance';

  @override
  String get scanDistanceTip => 'Environ 1 m';

  @override
  String get scanSharpness => 'Netteté';

  @override
  String get scanSharpnessTip => 'Restez stable';

  @override
  String get scanShutter => 'Prendre la photo';

  @override
  String get scanUnavailable =>
      'Caméra indisponible. Importez une photo depuis la galerie.';

  @override
  String get guestSheetTitle => 'Créez votre compte gratuit';

  @override
  String get analysisTitle => 'Analyse en cours';

  @override
  String get analysisStep1 => 'Photos vérifiées';

  @override
  String get analysisStep2 => 'Zones abîmées repérées';

  @override
  String get analysisStep3 => 'Comparaison avec les prix du marché';

  @override
  String get analysisReady => 'Estimation prête';

  @override
  String get resultQuestion => 'Une question';

  @override
  String get resultDisclaimer =>
      'Estimation indicative, le devis du garagiste reste la référence.';

  @override
  String get overallLight => 'Dégâts légers';

  @override
  String get overallModerate => 'Dégâts modérés';

  @override
  String get overallSevere => 'Dégâts importants';

  @override
  String garagesOpenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count garages ouverts',
      one: '1 garage ouvert',
      zero: 'Aucun garage ouvert',
    );
    return '$_temp0';
  }

  @override
  String garageClosesAt(String time) {
    return 'Ferme à $time';
  }

  @override
  String get garageCall => 'Appeler';

  @override
  String get garageDirections => 'Itinéraire';

  @override
  String get garageNearest => 'Le plus proche';

  @override
  String get garageSpecBodywork => 'Carrosserie';

  @override
  String get garageSpecMechanics => 'Mécanique';

  @override
  String get garageSpecPaint => 'Peinture';

  @override
  String get garageHours => 'Horaires';

  @override
  String get garageWeekdays => 'Lundi – samedi';

  @override
  String get garageSunday => 'Dimanche';

  @override
  String get garageSendTip =>
      'Envoyez votre estimation au garage avant de venir.';

  @override
  String get chatLastEstimation => 'Votre dernière estimation';

  @override
  String get chatMic => 'Message vocal';

  @override
  String get chatMicSoon => 'Le micro arrive bientôt.';

  @override
  String get reportOpen => 'Ce n\'est pas correct ?';

  @override
  String get reportTitle => 'Qu\'est-ce qui ne va pas ?';

  @override
  String get reportFalseDamage => 'Ce dégât n\'existe pas';

  @override
  String get reportMissingDamage => 'Il manque un dégât';

  @override
  String get reportWrongPart => 'Mauvaise pièce';

  @override
  String get reportTapHint =>
      'Touchez la photo pour montrer le dégât oublié (5 points au maximum).';

  @override
  String get reportComment => 'Commentaire (facultatif)';

  @override
  String get reportConsent =>
      'J\'accepte que ma photo serve à améliorer MaScan';

  @override
  String get reportSend => 'Envoyer';

  @override
  String get reportThanks => 'Merci, votre signalement a été envoyé.';

  @override
  String get reportAlreadySent => 'Vous avez déjà signalé cette estimation.';

  @override
  String get authContinueWithGoogle => 'Continuer avec Google';

  @override
  String get loginForgotNeedEmail =>
      'Saisissez d\'abord votre adresse e-mail, puis touchez « Mot de passe oublié ? ».';

  @override
  String loginForgotSent(String email) {
    return 'Si un compte existe pour $email, un lien pour changer le mot de passe vient d\'y être envoyé.';
  }

  @override
  String get verifyResent =>
      'Un nouveau lien de confirmation vient d\'être envoyé.';

  @override
  String get errorTooManyAttempts =>
      'Trop de tentatives. Réessayez dans quelques minutes.';

  @override
  String get settingsDeleteAccount => 'Supprimer mon compte';

  @override
  String get deleteAccountTitle => 'Supprimer votre compte ?';

  @override
  String get deleteAccountBody =>
      'Vos estimations, vos photos et votre compte seront effacés définitivement. Cette action est irréversible.';

  @override
  String get deleteAccountConfirm => 'Supprimer définitivement';

  @override
  String get actionCancel => 'Annuler';

  @override
  String get errorRecentLogin =>
      'Par sécurité, déconnectez-vous, reconnectez-vous, puis supprimez à nouveau votre compte.';

  @override
  String get settingsCredits => 'Crédits et licences';

  @override
  String get creditsTitle => 'Crédits';

  @override
  String get creditsIntro =>
      'MaScan remercie les auteurs des images et des polices utilisées. Touchez une ligne pour ouvrir la source.';

  @override
  String get creditsDatasets => 'Images d\'entraînement de l\'IA';

  @override
  String get creditsPhotos => 'Photos de voitures intactes';

  @override
  String get creditsFonts => 'Polices';

  @override
  String get creditsSoftware => 'Licences des logiciels libres';
}
