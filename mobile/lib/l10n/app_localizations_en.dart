// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appBrand => 'MaScan';

  @override
  String get menuLanguage => 'LANGUAGE';

  @override
  String get langFrench => 'Français';

  @override
  String get langArabic => 'العربية';

  @override
  String get langEnglish => 'English';

  @override
  String get loginTitle => 'Sign In';

  @override
  String get loginSubtitle => 'Access your account';

  @override
  String get loginButton => 'Sign in';

  @override
  String get loginNoAccount => 'Don\'t have an account? ';

  @override
  String get loginSignUp => 'Sign up';

  @override
  String get registerTitle => 'Sign Up';

  @override
  String get registerSubtitle => 'Create your personal space';

  @override
  String get registerButton => 'Create my account';

  @override
  String get registerHasAccount => 'Already have an account? ';

  @override
  String get registerLoginLink => 'Sign in';

  @override
  String get registerTabEmail => 'Email';

  @override
  String get registerTabPhone => 'Phone';

  @override
  String get fieldEmail => 'Email address';

  @override
  String get fieldPassword => 'Password';

  @override
  String get fieldName => 'Full name';

  @override
  String get errorEmailInvalid => 'Invalid email address (e.g. name@domain.ma)';

  @override
  String get errorPasswordMin => 'At least 8 characters';

  @override
  String get errorRequired => 'Required';

  @override
  String get errorPhoneInvalid =>
      'Invalid Moroccan number (e.g. 06 12 34 56 78)';

  @override
  String get appTitle => 'MaScan';

  @override
  String get actionBack => 'Back';

  @override
  String get actionRetry => 'Try again';

  @override
  String get actionRefresh => 'Refresh';

  @override
  String get actionClear => 'Clear conversation';

  @override
  String get actionLogout => 'Sign out';

  @override
  String get errorNetwork => 'Server unreachable. Check your connection.';

  @override
  String get errorInvalidCredentials => 'Incorrect email or password';

  @override
  String get errorSessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get errorEmailTaken => 'This address is already in use';

  @override
  String get errorValidation => 'Some information is invalid';

  @override
  String get errorNotFound => 'Not found';

  @override
  String get errorServer => 'The server ran into a problem. Please try later.';

  @override
  String get errorUnknown => 'An unexpected error occurred';

  @override
  String get errorLimitReached =>
      'You\'ve reached today\'s message limit. Try again tomorrow.';

  @override
  String amountMad(String amount) {
    return 'MAD $amount';
  }

  @override
  String get estimationTakePhoto => 'Take a photo';

  @override
  String get estimationNewParts => 'New parts';

  @override
  String get estimationUsedParts => 'Good used parts';

  @override
  String get estimationDamages => 'Detected damage';

  @override
  String get estimationNoDamage => 'No damage detected on this photo.';

  @override
  String get severityLight => 'Light';

  @override
  String get severityModerate => 'Moderate';

  @override
  String get severitySevere => 'Severe';

  @override
  String get historySubtitle => 'Your past estimates';

  @override
  String get historyEmpty => 'No estimates yet. Take a photo to get started.';

  @override
  String get historyDetail => 'Estimate details';

  @override
  String get chatTitle => 'Assistant';

  @override
  String get chatSubtitle => 'Your bodywork expert';

  @override
  String get chatEmpty => 'Ask about bodywork and parts prices in Morocco.';

  @override
  String get chatHint => 'Ask your question…';

  @override
  String get chatSend => 'Send';

  @override
  String get listSeparator => ', ';

  @override
  String historyPartsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count damaged parts',
      one: '1 damaged part',
      zero: 'No parts',
    );
    return '$_temp0';
  }

  @override
  String get authEyebrowLogin => 'CLIENT AREA';

  @override
  String get authEyebrowRegister => 'CREATE AN ACCOUNT';

  @override
  String get loginForgotPassword => 'Forgot password?';

  @override
  String get fieldPhone => 'Mobile number';

  @override
  String get errorPasswordMismatch => 'Passwords do not match';

  @override
  String get errorNameShort => 'At least 2 letters';

  @override
  String get errorTermsRequired => 'Please accept the terms of use';

  @override
  String get registerTermsPrefix => 'I accept the ';

  @override
  String get registerTermsLink => 'terms of use';

  @override
  String get passwordStrengthWeak => 'Weak';

  @override
  String get passwordStrengthFair => 'Fair';

  @override
  String get passwordStrengthGood => 'Good';

  @override
  String get passwordStrengthStrong => 'Strong';

  @override
  String passwordStrengthLabel(String level) {
    return 'Strength: $level';
  }

  @override
  String get actionShowPassword => 'Show password';

  @override
  String get actionHidePassword => 'Hide password';

  @override
  String get homeGallery => 'Gallery';

  @override
  String get resultTitle => 'Your estimate';

  @override
  String get resultTotalLabel => 'Estimated total';

  @override
  String get resultNewPhoto => 'New photo';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get chatSuggest1 => 'New or used: which should I choose?';

  @override
  String get chatSuggest2 => 'How many days does the repair take?';

  @override
  String get chatSuggest3 => 'How do I avoid surprises at the garage?';

  @override
  String get chatTyping => 'The expert is typing…';

  @override
  String get errorEmailTooLong =>
      'Email address too long (254 characters max.)';

  @override
  String get errorPasswordMax => '64 characters maximum';

  @override
  String get errorPasswordCommon =>
      'Password too common, please choose another one';

  @override
  String get errorPasswordEdgeSpaces =>
      'The password can\'t start or end with a space';

  @override
  String get errorNameLong => '50 characters maximum';

  @override
  String get errorNameChars => 'Letters, spaces, hyphen and apostrophe only';

  @override
  String get errorOtpInvalid => 'The code has 6 digits';

  @override
  String get fieldOtp => 'Verification code';

  @override
  String get errorImageTooLarge => 'Photo too large (10 MB maximum).';

  @override
  String get errorImageType =>
      'Format not accepted: send a JPEG, PNG or WebP photo.';

  @override
  String get errorImageUnreadable =>
      'This image is unreadable or damaged. Please retake the photo.';

  @override
  String get errorNoPartDetected =>
      'The AI isn\'t sure what it sees. Retake the photo with the damaged area well framed.';

  @override
  String get introTitle => 'The right price, the right garage';

  @override
  String get introScanDone => 'Scan complete';

  @override
  String get introStart => 'Get started';

  @override
  String get welcomeBadge => 'Verified garages near you';

  @override
  String get welcomeTitle => 'In good hands, from the very first photo';

  @override
  String get welcomeCreateAccount => 'Create an account';

  @override
  String get welcomeLogin => 'Log in';

  @override
  String get welcomeTryGuest => 'Try without an account';

  @override
  String get guestNotice =>
      'A free account will be required to receive the estimate';

  @override
  String get verifyTitle => 'Check your inbox';

  @override
  String get verifyBody => 'We sent a confirmation link to';

  @override
  String get verifyChangeAddress => 'Change address';

  @override
  String get verifyOpenMailbox => 'Open my mailbox';

  @override
  String verifyResendIn(String time) {
    return 'Resend the link in $time';
  }

  @override
  String get verifyResend => 'Resend the link';

  @override
  String get navHome => 'Home';

  @override
  String get navScans => 'My scans';

  @override
  String get navGarages => 'Garages';

  @override
  String get navAssistant => 'Assistant';

  @override
  String homeHello(String name) {
    return 'Hello $name';
  }

  @override
  String get homeHelloAnon => 'Hello';

  @override
  String get homeQuestion => 'What happened?';

  @override
  String get homeScanTitle => 'Snap the damage, AI estimates the repair.';

  @override
  String get homeScan => 'Scan';

  @override
  String get homeNearbyGarages => 'Open garages near you';

  @override
  String get garageOpen => 'Open';

  @override
  String get garageClosed => 'Closed';

  @override
  String garageDistance(String km) {
    return '$km km';
  }

  @override
  String scanPhotoCount(int current, int total) {
    return 'Photo $current of $total';
  }

  @override
  String get scanHint => 'Frame the damaged area within the corners';

  @override
  String get scanLight => 'Light';

  @override
  String get scanLightGood => 'Good';

  @override
  String get scanLightLow => 'Too dark';

  @override
  String get scanLightTip => 'Daylight';

  @override
  String get scanDistance => 'Distance';

  @override
  String get scanDistanceTip => 'About 1 m';

  @override
  String get scanSharpness => 'Sharpness';

  @override
  String get scanSharpnessTip => 'Hold steady';

  @override
  String get scanShutter => 'Take the photo';

  @override
  String get scanUnavailable =>
      'Camera unavailable. Import a photo from the gallery.';

  @override
  String get guestSheetTitle => 'Create your free account';

  @override
  String get analysisTitle => 'Analysis in progress';

  @override
  String get analysisStep1 => 'Photos checked';

  @override
  String get analysisStep2 => 'Damaged areas spotted';

  @override
  String get analysisStep3 => 'Comparing with market prices';

  @override
  String get analysisReady => 'Estimate ready';

  @override
  String get resultQuestion => 'Ask a question';

  @override
  String get resultDisclaimer =>
      'Indicative estimate; the garage\'s quote remains the reference.';

  @override
  String get overallLight => 'Light damage';

  @override
  String get overallModerate => 'Moderate damage';

  @override
  String get overallSevere => 'Major damage';

  @override
  String garagesOpenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open garages',
      one: '1 open garage',
      zero: 'No open garage',
    );
    return '$_temp0';
  }

  @override
  String garageClosesAt(String time) {
    return 'Closes at $time';
  }

  @override
  String get garageCall => 'Call';

  @override
  String get garageDirections => 'Directions';

  @override
  String get garageNearest => 'Nearest';

  @override
  String get garageSpecBodywork => 'Bodywork';

  @override
  String get garageSpecMechanics => 'Mechanics';

  @override
  String get garageSpecPaint => 'Paint';

  @override
  String get garageHours => 'Opening hours';

  @override
  String get garageWeekdays => 'Monday – Saturday';

  @override
  String get garageSunday => 'Sunday';

  @override
  String get garageSendTip =>
      'Send your estimate to the garage before you come.';

  @override
  String get chatLastEstimation => 'Your latest estimate';

  @override
  String get chatMic => 'Voice message';

  @override
  String get chatMicSoon => 'Voice input is coming soon.';

  @override
  String get reportOpen => 'Is this not right?';

  @override
  String get reportTitle => 'What is wrong?';

  @override
  String get reportFalseDamage => 'This damage doesn\'t exist';

  @override
  String get reportMissingDamage => 'A damage is missing';

  @override
  String get reportWrongPart => 'Wrong part';

  @override
  String get reportTapHint =>
      'Tap the photo to show the missed damage (up to 5 points).';

  @override
  String get reportComment => 'Comment (optional)';

  @override
  String get reportConsent =>
      'I agree that my photo may be used to improve MaScan';

  @override
  String get reportSend => 'Send';

  @override
  String get reportThanks => 'Thank you, your report has been sent.';

  @override
  String get reportAlreadySent => 'You have already reported this estimate.';

  @override
  String get authContinueWithGoogle => 'Continue with Google';

  @override
  String get loginForgotNeedEmail =>
      'Enter your email address first, then tap “Forgot password?”.';

  @override
  String loginForgotSent(String email) {
    return 'If an account exists for $email, a link to change the password has just been sent there.';
  }

  @override
  String get verifyResent => 'A new confirmation link has just been sent.';

  @override
  String get errorTooManyAttempts =>
      'Too many attempts. Try again in a few minutes.';

  @override
  String get settingsDeleteAccount => 'Delete my account';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountBody =>
      'Your estimates, photos and account will be permanently erased. This cannot be undone.';

  @override
  String get deleteAccountConfirm => 'Delete permanently';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get errorRecentLogin =>
      'For security, sign out, sign in again, then delete your account again.';

  @override
  String get settingsCredits => 'Credits and licences';

  @override
  String get creditsTitle => 'Credits';

  @override
  String get creditsIntro =>
      'MaScan thanks the authors of the images and fonts it uses. Tap a line to open the source.';

  @override
  String get creditsDatasets => 'AI training images';

  @override
  String get creditsPhotos => 'Photos of undamaged cars';

  @override
  String get creditsFonts => 'Fonts';

  @override
  String get creditsSoftware => 'Open-source software licences';
}
