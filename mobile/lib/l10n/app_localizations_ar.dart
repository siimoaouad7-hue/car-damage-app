// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appBrand => 'MaScan';

  @override
  String get menuLanguage => 'اللغة';

  @override
  String get langFrench => 'Français';

  @override
  String get langArabic => 'العربية';

  @override
  String get langEnglish => 'English';

  @override
  String get loginTitle => 'تسجيل الدخول';

  @override
  String get loginSubtitle => 'ادخل إلى حسابك';

  @override
  String get loginButton => 'تسجيل الدخول';

  @override
  String get loginNoAccount => 'ليس لديك حساب؟ ';

  @override
  String get loginSignUp => 'إنشاء حساب';

  @override
  String get registerTitle => 'إنشاء حساب';

  @override
  String get registerSubtitle => 'أنشئ فضاءك الشخصي';

  @override
  String get registerButton => 'إنشاء حسابي';

  @override
  String get registerHasAccount => 'لديك حساب؟ ';

  @override
  String get registerLoginLink => 'تسجيل الدخول';

  @override
  String get registerTabEmail => 'البريد';

  @override
  String get registerTabPhone => 'الهاتف';

  @override
  String get fieldEmail => 'البريد الإلكتروني';

  @override
  String get fieldPassword => 'كلمة المرور';

  @override
  String get fieldName => 'الاسم الكامل';

  @override
  String get errorEmailInvalid =>
      'بريد إلكتروني غير صالح (مثال: name@domain.ma)';

  @override
  String get errorPasswordMin => '8 أحرف على الأقل';

  @override
  String get errorRequired => 'مطلوب';

  @override
  String get errorPhoneInvalid => 'رقم مغربي غير صالح (مثال: 06 12 34 56 78)';

  @override
  String get appTitle => 'MaScan';

  @override
  String get actionBack => 'رجوع';

  @override
  String get actionRetry => 'إعادة المحاولة';

  @override
  String get actionRefresh => 'تحديث';

  @override
  String get actionClear => 'مسح المحادثة';

  @override
  String get actionLogout => 'تسجيل الخروج';

  @override
  String get errorNetwork => 'تعذّر الاتصال بالخادم. تحقّق من اتصالك.';

  @override
  String get errorInvalidCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة';

  @override
  String get errorSessionExpired =>
      'انتهت صلاحية جلستك. يرجى تسجيل الدخول من جديد.';

  @override
  String get errorEmailTaken => 'هذا العنوان مستخدم بالفعل';

  @override
  String get errorValidation => 'بعض المعلومات غير صالحة';

  @override
  String get errorNotFound => 'العنصر غير موجود';

  @override
  String get errorServer => 'يواجه الخادم مشكلة. حاول لاحقًا.';

  @override
  String get errorUnknown => 'حدث خطأ غير متوقع';

  @override
  String get errorLimitReached =>
      'بلغت الحد الأقصى للرسائل اليوم. حاول مرة أخرى غدًا.';

  @override
  String amountMad(String amount) {
    return '$amount درهم';
  }

  @override
  String get estimationTakePhoto => 'التقاط صورة';

  @override
  String get estimationNewParts => 'قطع جديدة';

  @override
  String get estimationUsedParts => 'مستعملة بحالة جيدة';

  @override
  String get estimationDamages => 'الأضرار المكتشفة';

  @override
  String get estimationNoDamage => 'لم يُكتشف أي ضرر في هذه الصورة.';

  @override
  String get severityLight => 'خفيف';

  @override
  String get severityModerate => 'متوسط';

  @override
  String get severitySevere => 'كبير';

  @override
  String get historySubtitle => 'تقديراتك السابقة';

  @override
  String get historyEmpty => 'لا توجد تقديرات بعد. التقط صورة للبدء.';

  @override
  String get historyDetail => 'تفاصيل التقدير';

  @override
  String get chatTitle => 'المساعد';

  @override
  String get chatSubtitle => 'خبيرك في هيكل السيارات';

  @override
  String get chatEmpty =>
      'اطرح أسئلتك حول هيكل السيارة وأسعار القطع في المغرب.';

  @override
  String get chatHint => 'اكتب سؤالك…';

  @override
  String get chatSend => 'إرسال';

  @override
  String get listSeparator => '، ';

  @override
  String historyPartsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قطعة متضررة',
      few: '$count قطع متضررة',
      two: 'قطعتان متضررتان',
      one: 'قطعة متضررة واحدة',
      zero: 'لا توجد قطع',
    );
    return '$_temp0';
  }

  @override
  String get authEyebrowLogin => 'فضاء العملاء';

  @override
  String get authEyebrowRegister => 'حساب جديد';

  @override
  String get loginForgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get fieldPhone => 'رقم الهاتف المحمول';

  @override
  String get errorPasswordMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get errorNameShort => 'حرفان على الأقل';

  @override
  String get errorTermsRequired => 'يرجى قبول شروط الاستخدام';

  @override
  String get registerTermsPrefix => 'أوافق على ';

  @override
  String get registerTermsLink => 'شروط الاستخدام';

  @override
  String get passwordStrengthWeak => 'ضعيفة';

  @override
  String get passwordStrengthFair => 'متوسطة';

  @override
  String get passwordStrengthGood => 'جيدة';

  @override
  String get passwordStrengthStrong => 'قوية جدًا';

  @override
  String passwordStrengthLabel(String level) {
    return 'قوة كلمة المرور: $level';
  }

  @override
  String get actionShowPassword => 'إظهار كلمة المرور';

  @override
  String get actionHidePassword => 'إخفاء كلمة المرور';

  @override
  String get homeGallery => 'المعرض';

  @override
  String get resultTitle => 'تقديرك';

  @override
  String get resultTotalLabel => 'المجموع التقديري';

  @override
  String get resultNewPhoto => 'صورة جديدة';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get chatSuggest1 => 'جديد أم مستعمل: ماذا أختار؟';

  @override
  String get chatSuggest2 => 'كم يوما يستغرق الإصلاح؟';

  @override
  String get chatSuggest3 => 'كيف أتجنب المفاجآت في الكراج؟';

  @override
  String get chatTyping => 'الخبير يكتب…';

  @override
  String get errorEmailTooLong =>
      'البريد الإلكتروني طويل جدًا (254 حرفًا كحد أقصى)';

  @override
  String get errorPasswordMax => '64 حرفًا كحد أقصى';

  @override
  String get errorPasswordCommon => 'كلمة المرور شائعة جدًا، اختر كلمة أخرى';

  @override
  String get errorPasswordEdgeSpaces =>
      'يجب ألا تبدأ كلمة المرور أو تنتهي بمسافة';

  @override
  String get errorNameLong => '50 حرفًا كحد أقصى';

  @override
  String get errorNameChars => 'حروف ومسافات وشرطة وفاصلة علوية فقط';

  @override
  String get errorOtpInvalid => 'الرمز يتكون من 6 أرقام';

  @override
  String get fieldOtp => 'رمز التحقق';

  @override
  String get errorImageTooLarge => 'الصورة كبيرة جدًا (10 ميغابايت كحد أقصى).';

  @override
  String get errorImageType =>
      'صيغة غير مقبولة: أرسل صورة JPEG أو PNG أو WebP.';

  @override
  String get errorImageUnreadable =>
      'تعذّرت قراءة هذه الصورة. أعد التقاط الصورة.';

  @override
  String get errorNoPartDetected =>
      'الذكاء الاصطناعي غير متأكد مما يراه. أعد التقاط الصورة مع تأطير المنطقة المتضررة جيدًا.';

  @override
  String get introTitle => 'السعر المناسب، الكراج المناسب';

  @override
  String get introScanDone => 'اكتمل الفحص';

  @override
  String get introStart => 'ابدأ';

  @override
  String get welcomeBadge => 'ميكانيكيون موثوقون بالقرب منك';

  @override
  String get welcomeTitle => 'في أيدٍ أمينة، من أول صورة';

  @override
  String get welcomeCreateAccount => 'إنشاء حساب';

  @override
  String get welcomeLogin => 'تسجيل الدخول';

  @override
  String get welcomeTryGuest => 'جرّب بدون حساب';

  @override
  String get guestNotice => 'سيُطلب منك حساب مجاني لتلقي التقدير';

  @override
  String get verifyTitle => 'تحقق من بريدك الإلكتروني';

  @override
  String get verifyBody => 'أرسلنا رابط التأكيد إلى';

  @override
  String get verifyChangeAddress => 'تغيير العنوان';

  @override
  String get verifyOpenMailbox => 'فتح بريدي';

  @override
  String verifyResendIn(String time) {
    return 'إعادة إرسال الرابط بعد $time';
  }

  @override
  String get verifyResend => 'إعادة إرسال الرابط';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navScans => 'فحوصاتي';

  @override
  String get navGarages => 'الميكانيكيون';

  @override
  String get navAssistant => 'المساعد';

  @override
  String homeHello(String name) {
    return 'مرحبا $name';
  }

  @override
  String get homeHelloAnon => 'مرحبا';

  @override
  String get homeQuestion => 'ماذا حدث؟';

  @override
  String get homeScanTitle => 'صوّر الضرر، والذكاء الاصطناعي يقدّر الإصلاح.';

  @override
  String get homeScan => 'مسح';

  @override
  String get homeNearbyGarages => 'ميكانيكيون مفتوحون بالقرب منك';

  @override
  String get garageOpen => 'مفتوح';

  @override
  String get garageClosed => 'مغلق';

  @override
  String garageDistance(String km) {
    return '$km كم';
  }

  @override
  String scanPhotoCount(int current, int total) {
    return 'صورة $current من $total';
  }

  @override
  String get scanHint => 'ضع المنطقة المتضررة داخل الزوايا';

  @override
  String get scanLight => 'الإضاءة';

  @override
  String get scanLightGood => 'جيدة';

  @override
  String get scanLightLow => 'مظلمة جدًا';

  @override
  String get scanLightTip => 'ضوء النهار';

  @override
  String get scanDistance => 'المسافة';

  @override
  String get scanDistanceTip => 'حوالي 1 م';

  @override
  String get scanSharpness => 'الوضوح';

  @override
  String get scanSharpnessTip => 'ثبّت الهاتف';

  @override
  String get scanShutter => 'التقاط الصورة';

  @override
  String get scanUnavailable => 'الكاميرا غير متاحة. استورد صورة من المعرض.';

  @override
  String get guestSheetTitle => 'أنشئ حسابك المجاني';

  @override
  String get analysisTitle => 'جارٍ التحليل';

  @override
  String get analysisStep1 => 'تم التحقق من الصور';

  @override
  String get analysisStep2 => 'تم تحديد المناطق المتضررة';

  @override
  String get analysisStep3 => 'مقارنة مع أسعار السوق';

  @override
  String get analysisReady => 'التقدير جاهز';

  @override
  String get resultQuestion => 'لدي سؤال';

  @override
  String get resultDisclaimer =>
      'تقدير استرشادي، ويبقى عرض سعر الميكانيكي هو المرجع.';

  @override
  String get overallLight => 'أضرار خفيفة';

  @override
  String get overallModerate => 'أضرار متوسطة';

  @override
  String get overallSevere => 'أضرار كبيرة';

  @override
  String garagesOpenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ورشة مفتوحة',
      many: '$count ورشة مفتوحة',
      few: '$count ورشات مفتوحة',
      two: 'ورشتان مفتوحتان',
      one: 'ورشة واحدة مفتوحة',
      zero: 'لا توجد ورشة مفتوحة',
    );
    return '$_temp0';
  }

  @override
  String garageClosesAt(String time) {
    return 'يغلق على $time';
  }

  @override
  String get garageCall => 'اتصال';

  @override
  String get garageDirections => 'الاتجاهات';

  @override
  String get garageNearest => 'الأقرب إليك';

  @override
  String get garageSpecBodywork => 'إصلاح الهيكل';

  @override
  String get garageSpecMechanics => 'الميكانيك';

  @override
  String get garageSpecPaint => 'الصباغة';

  @override
  String get garageHours => 'أوقات العمل';

  @override
  String get garageWeekdays => 'الإثنين – السبت';

  @override
  String get garageSunday => 'الأحد';

  @override
  String get garageSendTip => 'أرسل تقديرك إلى الورشة قبل القدوم.';

  @override
  String get chatLastEstimation => 'آخر تقدير لك';

  @override
  String get chatMic => 'رسالة صوتية';

  @override
  String get chatMicSoon => 'الميكروفون قريبًا.';

  @override
  String get reportOpen => 'هل هذا غير صحيح؟';

  @override
  String get reportTitle => 'ما المشكلة؟';

  @override
  String get reportFalseDamage => 'هذا الضرر غير موجود';

  @override
  String get reportMissingDamage => 'هناك ضرر ناقص';

  @override
  String get reportWrongPart => 'قطعة خاطئة';

  @override
  String get reportTapHint =>
      'المس الصورة لتحديد الضرر المنسي (5 نقاط كحد أقصى).';

  @override
  String get reportComment => 'تعليق (اختياري)';

  @override
  String get reportConsent => 'أوافق على استخدام صورتي لتحسين MaScan';

  @override
  String get reportSend => 'إرسال';

  @override
  String get reportThanks => 'شكرًا، تم إرسال بلاغك.';

  @override
  String get reportAlreadySent => 'لقد أبلغت عن هذا التقدير من قبل.';

  @override
  String get authContinueWithGoogle => 'المتابعة عبر Google';

  @override
  String get loginForgotNeedEmail =>
      'أدخل بريدك الإلكتروني أولاً، ثم اضغط على « نسيت كلمة المرور؟ ».';

  @override
  String loginForgotSent(String email) {
    return 'إذا كان هناك حساب للعنوان $email، فقد أُرسل إليه للتو رابط لتغيير كلمة المرور.';
  }

  @override
  String get verifyResent => 'تم إرسال رابط تأكيد جديد.';

  @override
  String get errorTooManyAttempts =>
      'محاولات كثيرة جدًا. حاول مرة أخرى بعد بضع دقائق.';

  @override
  String get settingsDeleteAccount => 'حذف حسابي';

  @override
  String get deleteAccountTitle => 'حذف حسابك؟';

  @override
  String get deleteAccountBody =>
      'سيتم حذف تقديراتك وصورك وحسابك نهائيًا. لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get deleteAccountConfirm => 'حذف نهائي';

  @override
  String get actionCancel => 'إلغاء';

  @override
  String get errorRecentLogin =>
      'لأسباب أمنية، سجّل الخروج ثم سجّل الدخول من جديد، ثم احذف حسابك مرة أخرى.';

  @override
  String get settingsCredits => 'الاعتمادات والتراخيص';

  @override
  String get creditsTitle => 'الاعتمادات';

  @override
  String get creditsIntro =>
      'يشكر MaScan مؤلفي الصور والخطوط المستخدمة. المس سطرًا لفتح المصدر.';

  @override
  String get creditsDatasets => 'صور تدريب الذكاء الاصطناعي';

  @override
  String get creditsPhotos => 'صور سيارات سليمة';

  @override
  String get creditsFonts => 'الخطوط';

  @override
  String get creditsSoftware => 'تراخيص البرمجيات الحرة';
}
