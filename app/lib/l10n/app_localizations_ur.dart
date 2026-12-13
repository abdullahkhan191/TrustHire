// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppStringsUr extends AppStrings {
  AppStringsUr([String locale = 'ur']) : super(locale);

  @override
  String get appTitle => 'ٹرسٹ ہائر';

  @override
  String get languageName => 'اردو';

  @override
  String get navMap => 'نقشہ';

  @override
  String get navJobs => 'کام';

  @override
  String get navSettings => 'ترتیبات';

  @override
  String get postAJob => 'کام لگائیں';

  @override
  String chooseOffer(String amount) {
    return '$amount پر منتخب کریں';
  }

  @override
  String get chooseAnOffer => 'کوئی پیشکش منتخب کریں';

  @override
  String jobCountOf(int shown, int total) {
    return '$total میں سے $shown کام';
  }

  @override
  String get showAsList => 'فہرست میں دکھائیں';

  @override
  String get showOnMap => 'نقشے پر دکھائیں';

  @override
  String get ask => 'پوچھیں';

  @override
  String get yourJobsTab => 'آپ کے کام';

  @override
  String get moreActions => 'مزید اختیارات';

  @override
  String get nearbyWork => 'قریبی کام';

  @override
  String get findWork => 'کام تلاش کریں';

  @override
  String jobCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count کام',
      one: '1 کام',
    );
    return '$_temp0';
  }

  @override
  String jobCountFiltered(int shown, int total) {
    return '$total میں سے $shown';
  }

  @override
  String get loadingJobs => 'قریبی کام لوڈ ہو رہے ہیں…';

  @override
  String get couldNotLoadJobs =>
      'کام لوڈ نہیں ہو سکے۔ دوبارہ کوشش کے لیے نیچے کھینچیں۔';

  @override
  String get close => 'بند کریں';

  @override
  String get dismiss => 'ہٹا دیں';

  @override
  String get showAllJobs => 'سارے کام دکھائیں';

  @override
  String get nearMeLabel => 'میرے قریب';

  @override
  String clusterLabel(int count) {
    return 'یہاں $count کام ہیں۔ قریب سے دیکھنے کے لیے دبائیں۔';
  }

  @override
  String get mapLabel => 'قریبی کاموں کا نقشہ';

  @override
  String get yourLocation => 'آپ کی جگہ';

  @override
  String get mapImagesNotLoading =>
      'نقشے کی تصویریں نہیں آ رہیں۔ کام پھر بھی صحیح جگہ پر دکھائے جا رہے ہیں۔';

  @override
  String get noJobsMatchHere =>
      'یہاں کوئی کام نہیں ملا۔ بڑا علاقہ یا کوئی اور وقت آزمائیں۔';

  @override
  String get locationOff =>
      'جگہ کی اجازت بند ہے۔ آپ پھر بھی نقشہ ہلا کر خود علاقہ چن سکتے ہیں۔';

  @override
  String get locationOffForApp =>
      'اس ایپ کے لیے جگہ کی اجازت بند ہے۔ آپ پھر بھی نقشہ ہلا کر خود علاقہ چن سکتے ہیں۔';

  @override
  String get locationServiceOff =>
      'اس فون پر جگہ کی سہولت بند ہے۔ آپ پھر بھی نقشہ ہلا کر خود علاقہ چن سکتے ہیں۔';

  @override
  String get locationNotFound =>
      'آپ کی جگہ نہیں مل سکی۔ آپ پھر بھی نقشہ ہلا کر خود علاقہ چن سکتے ہیں۔';

  @override
  String get searchJobs => 'کام ڈھونڈیں';

  @override
  String get clearSearch => 'تلاش صاف کریں';

  @override
  String get todaysJobs => 'آج کے کام';

  @override
  String get tomorrow => 'کل';

  @override
  String get thisWeek => 'اس ہفتے';

  @override
  String get anyTime => 'کسی بھی وقت';

  @override
  String get nearMe => 'میرے قریب';

  @override
  String get anyDistance => 'کوئی بھی فاصلہ';

  @override
  String get withinFive => '5 کلومیٹر کے اندر';

  @override
  String get withinTen => '10 کلومیٹر کے اندر';

  @override
  String get voiceNote => 'آواز کا پیغام';

  @override
  String get photos => 'تصویریں';

  @override
  String get more => 'مزید';

  @override
  String get clear => 'صاف کریں';

  @override
  String get clearAll => 'سب صاف کریں';

  @override
  String get clearFilters => 'فلٹر ہٹا دیں';

  @override
  String get showJobs => 'کام دکھائیں';

  @override
  String get filterHowFar => 'کتنی دور';

  @override
  String get filterIncludes => 'اس میں کیا ہے';

  @override
  String get filterKindWarning =>
      'جن کاموں نے اپنی قسم نہیں بتائی وہ چھپ جائیں گے۔';

  @override
  String get noJobsYet => 'ابھی کوئی کام نہیں';

  @override
  String get postTheFirstJob => 'پہلا کام لگائیں تاکہ وہ یہاں دکھے۔';

  @override
  String get noJobsMatch => 'کوئی کام نہیں ملا';

  @override
  String get tryWiderArea => 'بڑا علاقہ یا کوئی اور وقت آزمائیں۔';

  @override
  String postedAgo(String when) {
    return '$when لگایا گیا';
  }

  @override
  String get onThisDevice => 'آپ کی پوسٹ';

  @override
  String get detailWhen => 'کب';

  @override
  String get detailPostedBy => 'لگانے والے';

  @override
  String get detailKindOfWork => 'کام کی قسم';

  @override
  String get generalAreaNotice =>
      'یہ عام علاقہ ہے۔ کام کرنے والا منتخب ہونے پر ٹھیک جگہ بتائی جاتی ہے۔';

  @override
  String get jobNoLongerHere => 'یہ کام اب یہاں نہیں ہے۔';

  @override
  String photoOfCount(int index, int total) {
    return '$total میں سے $index تصویر';
  }

  @override
  String photoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تصویریں',
      one: '1 تصویر',
    );
    return '$_temp0';
  }

  @override
  String get listen => 'سنیں';

  @override
  String get pause => 'روکیں';

  @override
  String get playing => 'چل رہا ہے';

  @override
  String get voiceNoteCouldNotPlay => 'یہ آواز کا پیغام نہیں چل سکا۔';

  @override
  String get postAJobTitle => 'کام لگائیں';

  @override
  String get editJobTitle => 'کام میں تبدیلی';

  @override
  String get whatWorkDoYouNeed => 'آپ کو کیا کام کروانا ہے؟';

  @override
  String get anyOneIsEnough =>
      'آواز کا پیغام، تصویر یا چھوٹا سا پیغام ڈالیں۔ ان میں سے ایک ہی کافی ہے۔';

  @override
  String get tellPeopleAboutTheJob => 'لوگوں کو کام کے بارے میں بتائیں';

  @override
  String get speakNaturally =>
      'آرام سے بولیں۔ پہلے سے کچھ تیار کرنے کی ضرورت نہیں۔';

  @override
  String get recordAVoiceNote => 'آواز کا پیغام ریکارڈ کریں';

  @override
  String get recording => 'ریکارڈ ہو رہا ہے…';

  @override
  String get stopRecording => 'ریکارڈنگ روکیں';

  @override
  String get discard => 'ختم کریں';

  @override
  String get voiceNoteAdded => 'آواز کا پیغام لگ گیا';

  @override
  String get recordAgain => 'دوبارہ ریکارڈ کریں';

  @override
  String get removeVoiceNote => 'آواز کا پیغام ہٹائیں';

  @override
  String get microphoneOff =>
      'مائیک کی اجازت بند ہے۔ آپ پھر بھی تصویر ڈال سکتے ہیں یا چھوٹا پیغام لکھ سکتے ہیں۔';

  @override
  String get takePhoto => 'تصویر کھینچیں';

  @override
  String get choosePhoto => 'تصویر چنیں';

  @override
  String get removePhoto => 'تصویر ہٹائیں';

  @override
  String get fieldTitle => 'عنوان';

  @override
  String get titleHint => 'چھوٹا سا عنوان۔ یہ بعد میں بھی ڈال سکتے ہیں۔';

  @override
  String get fieldMessage => 'پیغام';

  @override
  String get messageHint => 'اور کوئی بات جو بتانی ہو۔';

  @override
  String get fieldArea => 'علاقہ';

  @override
  String get areaHelp =>
      'عام علاقہ چنیں۔ جب تک آپ کسی کو منتخب نہیں کرتے، صرف یہی علاقہ نظر آتا ہے — پھر انہیں ٹھیک جگہ مل جاتی ہے۔';

  @override
  String get moveMapToChooseArea => 'علاقہ چننے کے لیے نقشہ ہلائیں';

  @override
  String get clearTime => 'وقت ہٹا دیں';

  @override
  String get whenIsWorkNeeded => 'کام کب کروانا ہے؟';

  @override
  String get whatTime => 'کس وقت؟';

  @override
  String get addAtLeastOne =>
      'کم از کم ایک آواز کا پیغام، تصویر یا پیغام ڈالیں۔';

  @override
  String get couldNotSave => 'آپ کا کام محفوظ نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get saveJob => 'کام لگائیں';

  @override
  String get saveChanges => 'تبدیلیاں محفوظ کریں';

  @override
  String get postedOnThisDevice => 'آپ کا کام اسی فون پر لگ گیا ہے۔';

  @override
  String get changesSaved => 'آپ کی تبدیلیاں اسی فون پر محفوظ ہو گئیں۔';

  @override
  String get editJob => 'کام بدلیں';

  @override
  String get deleteJob => 'کام مٹا دیں';

  @override
  String get deleteThisJob => 'یہ کام مٹا دیں؟';

  @override
  String get deleteJobExplanation =>
      'یہ اس فون سے ہٹ جائے گا۔ پھر واپس نہیں آ سکے گا۔';

  @override
  String get keepJob => 'کام رہنے دیں';

  @override
  String get jobDeleted => 'کام اس فون سے مٹا دیا گیا۔';

  @override
  String get settingsStorageNotice =>
      'یہ آزمائشی ایپ کام صرف اسی فون پر رکھتی ہے اور کوئی اکاؤنٹ نہیں چاہیے۔ کچھ بھی اپ لوڈ نہیں ہوتا، سوائے اس کے جو AI معاون چالو کرنے کے بعد بھیجتا ہے۔';

  @override
  String get appearance => 'شکل و صورت';

  @override
  String get themeSystem => 'فون کے مطابق';

  @override
  String get themeLight => 'روشن';

  @override
  String get themeDark => 'گہرا';

  @override
  String get language => 'زبان';

  @override
  String get restoreSeedExplanation =>
      'اصل مثالیں واپس لانے سے آپ کے اس فون پر بنائے ہوئے سارے کام ہٹ جائیں گے۔';

  @override
  String get restoreSeedData => 'اصل مثالیں واپس لائیں';

  @override
  String get restoreSeedTitle => 'اصل مثالیں واپس لائیں؟';

  @override
  String get restoreSeedWarning =>
      'آپ کے اس فون پر بنائے ہوئے کام ہٹ جائیں گے۔ پھر واپس نہیں آ سکیں گے۔';

  @override
  String get keepMyJobs => 'میرے کام رہنے دیں';

  @override
  String get seedRestored => 'اصل مثالیں واپس آ گئیں۔';

  @override
  String get voiceNoteJob => 'آواز والا کام';

  @override
  String get photoJob => 'تصویر والا کام';

  @override
  String get untitledJob => 'بغیر عنوان کام';

  @override
  String get veryClose => 'بہت قریب';

  @override
  String metresAway(int metres) {
    return '$metres میٹر دور';
  }

  @override
  String kilometresAway(String km) {
    return '$km کلومیٹر دور';
  }

  @override
  String metresPlain(int metres) {
    return '$metres میٹر';
  }

  @override
  String kilometresPlain(String km) {
    return '$km کلومیٹر';
  }

  @override
  String metresArea(int metres) {
    return '$metres میٹر کا علاقہ';
  }

  @override
  String kilometresArea(String km) {
    return '$km کلومیٹر کا علاقہ';
  }

  @override
  String todayAt(String time) {
    return 'آج، $time';
  }

  @override
  String clock(String time, String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'morning': 'صبح $time',
      'afternoon': 'دوپہر $time',
      'evening': 'شام $time',
      'other': 'رات $time',
    });
    return '$_temp0';
  }

  @override
  String tomorrowAt(String time) {
    return 'کل، $time';
  }

  @override
  String yesterdayAt(String time) {
    return 'گزشتہ کل، $time';
  }

  @override
  String dayAt(String day, String time) {
    return '$day، $time';
  }

  @override
  String wasOn(String date) {
    return '$date کو تھا';
  }

  @override
  String get justNow => 'ابھی';

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منٹ پہلے',
      one: '1 منٹ پہلے',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count گھنٹے پہلے',
      one: '1 گھنٹہ پہلے',
    );
    return '$_temp0';
  }

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دن پہلے',
      one: '1 دن پہلے',
    );
    return '$_temp0';
  }

  @override
  String get saveThisJob => 'یہ کام محفوظ کریں';

  @override
  String get removeFromSaved => 'محفوظ شدہ سے ہٹائیں';

  @override
  String get jobSaved => 'محفوظ ہو گیا۔ اسے محفوظ شدہ میں دیکھیں۔';

  @override
  String get jobUnsaved => 'محفوظ شدہ سے ہٹا دیا گیا۔';

  @override
  String get noSavedJobs => 'ابھی کچھ محفوظ نہیں';

  @override
  String get noSavedJobsMessage => 'کسی کام پر نشان دبائیں تاکہ وہ یہاں رہے۔';

  @override
  String get noPostings => 'آپ نے ابھی کوئی کام نہیں لگایا';

  @override
  String get noPostingsMessage => 'آپ جو کام لگائیں گے وہ یہاں آ جائے گا۔';

  @override
  String get savedTab => 'محفوظ شدہ';

  @override
  String get postedTab => 'لگائے ہوئے';

  @override
  String get savedJobGone => 'آپ کا محفوظ کیا ہوا ایک کام اب موجود نہیں۔';

  @override
  String get onboardWelcomeTitle => 'قریبی کام، آسان طریقے سے';

  @override
  String get onboardWelcomeBody =>
      'ٹرسٹ ہائر آپ کے قریب ہونے والے کام نقشے پر دکھاتی ہے۔ نہ اکاؤنٹ چاہیے، نہ کوئی فارم بھرنا ہے۔';

  @override
  String get onboardVoiceTitle => 'لکھنے کے بجائے بولیں';

  @override
  String get onboardVoiceBody =>
      'آواز کا پیغام، تصویر یا چند لفظ — کام لگانے کے لیے ان میں سے ایک ہی کافی ہے۔ فارم بھرنے کی ضرورت کبھی نہیں۔';

  @override
  String get onboardLocationTitle => 'آپ کے قریب کا کام';

  @override
  String get onboardLocationBody =>
      'اگر آپ اپنی جگہ بتائیں تو کام قربت کے حساب سے ترتیب دیے جاتے ہیں۔ آپ منع بھی کر سکتے ہیں اور پھر بھی سب کچھ استعمال کر سکتے ہیں — بس نقشہ خود ہلا لیں۔';

  @override
  String get onboardPrivacyNote =>
      'جب تک لوگ پیشکش دے رہے ہیں، آپ کی ٹھیک جگہ چھپی رہتی ہے۔ یہ صرف اُس شخص کو دی جاتی ہے جسے آپ منتخب کریں۔';

  @override
  String get onboardNext => 'آگے';

  @override
  String get onboardSkip => 'چھوڑ دیں';

  @override
  String get onboardAllowLocation => 'میری جگہ بتائیں';

  @override
  String get onboardNotNow => 'ابھی نہیں';

  @override
  String onboardStepOf(int step, int total) {
    return '$total میں سے $step قدم';
  }

  @override
  String get showIntroAgain => 'تعارف دوبارہ دکھائیں';

  @override
  String get introReset => 'اگلی بار ایپ کھولنے پر تعارف دکھایا جائے گا۔';

  @override
  String get tagPlumbing => 'پلمبنگ';

  @override
  String get tagElectrical => 'بجلی کا کام';

  @override
  String get tagPainting => 'رنگ و روغن';

  @override
  String get tagCarpentry => 'لکڑی کا کام';

  @override
  String get tagMasonry => 'راج مستری';

  @override
  String get tagConstruction => 'تعمیراتی کام';

  @override
  String get tagApplianceRepair => 'آلات کی مرمت';

  @override
  String get tagCleaning => 'صفائی';

  @override
  String get tagMoving => 'سامان کی منتقلی';

  @override
  String get tagDriving => 'ڈرائیونگ';

  @override
  String get tagGardening => 'باغبانی';

  @override
  String get tagTailoring => 'سلائی';

  @override
  String get tagCooking => 'کھانا پکانا';

  @override
  String get tagTutoring => 'پڑھائی';

  @override
  String get tagSecurity => 'حفاظت';

  @override
  String get tagLegal => 'قانونی مشورہ';

  @override
  String get tagMedical => 'طبی';

  @override
  String get tagBeauty => 'بناؤ سنگھار';

  @override
  String get tagMisc => 'عام کام';

  @override
  String get fieldTags => 'کام کی قسم';

  @override
  String get tagsHelp =>
      '1 سے 3 چنیں۔ اسی سے طے ہوتا ہے کہ آپ کا کام کون دیکھے گا۔';

  @override
  String get tradeSuggestion => 'آپ کے الفاظ سے یہ کام لگتا ہے:';

  @override
  String get tagsRequired => 'کم از کم ایک قسم چنیں۔';

  @override
  String get roleWorker => 'کام کی تلاش میں';

  @override
  String get roleHirer => 'کسی کو کام دینا ہے';

  @override
  String get myTrades => 'میرے کام';

  @override
  String get myTradesHelp =>
      'آپ کو عام کام خودبخود دکھتے ہیں۔ اپنا کام شامل کریں تو وہ بھی دکھنے لگیں گے۔';

  @override
  String get whatBringsYouHere => 'آپ یہاں کس لیے آئے ہیں';

  @override
  String get roleWorkerHelp =>
      'آپ کو اپنے قریب وہ کام نظر آئیں گے جو آپ کے ہنر سے ملتے ہیں۔';

  @override
  String get roleHirerHelp => 'آپ کام پوسٹ کرتے ہیں اور کرنے والا چنتے ہیں۔';

  @override
  String get generalWorkAlwaysOn =>
      'عام کام ہمیشہ آن رہتا ہے، تاکہ کوئی کام آپ سے نہ چھوٹے۔';

  @override
  String tradeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عام کام اور $count ہنر',
      one: 'عام کام اور 1 ہنر',
      zero: 'صرف عام کام',
    );
    return '$_temp0';
  }

  @override
  String get noJobsForTrades => 'آپ کے ہنر کے لیے یہاں کچھ نہیں';

  @override
  String get noJobsForTradesHelp =>
      'کام آپ تک تبھی پہنچتا ہے جب وہ آپ کے کسی ہنر سے ملے۔ مزید دیکھنے کے لیے ہنر شامل کریں۔';

  @override
  String get addATrade => 'ہنر شامل کریں';

  @override
  String get navInbox => 'ان باکس';

  @override
  String get navProfile => 'پروفائل';

  @override
  String get audioOnlyJob => 'صرف آواز میں بتایا گیا';

  @override
  String get addWordsForVoiceNote =>
      'کچھ لوگ آواز کا پیغام نہیں سن سکتے۔ یہاں چند الفاظ لکھنے سے وہ آپ کا کام ڈھونڈ سکیں گے۔';

  @override
  String get jobsNearby => 'اس نقشے پر کام';

  @override
  String get openDetails => 'تفصیل کھولیں';

  @override
  String get fieldStartingFare => 'ابتدائی کرایہ';

  @override
  String get startingFareHelp =>
      'ضروری نہیں۔ یہ صرف شروعات ہے، قیمت نہیں — کام کرنے والے اپنی پیشکش دیں گے۔';

  @override
  String get fareHint => 'روپے 2,000';

  @override
  String rupees(String amount) {
    return 'روپے $amount';
  }

  @override
  String startsAt(String amount) {
    return 'شروع $amount سے';
  }

  @override
  String get offerAFare => 'اپنی قیمت بتائیں';

  @override
  String get changeMyOffer => 'اپنی پیشکش بدلیں';

  @override
  String yourOffer(String fare) {
    return 'آپ نے $fare کی پیشکش کی';
  }

  @override
  String get sendOffer => 'پیشکش بھیجیں';

  @override
  String get withdrawOffer => 'واپس لیں';

  @override
  String get offerMessageHint => 'اگر کچھ بتانا ہو تو لکھیں (ضروری نہیں)';

  @override
  String get fareMustBePositive => 'صفر سے زیادہ رقم لکھیں۔';

  @override
  String get fareLooksTooHigh => 'یہ غلطی لگتی ہے۔ رقم دوبارہ دیکھ لیں۔';

  @override
  String get offersOnThisJob => 'پیشکشیں';

  @override
  String offerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count پیشکشیں',
      one: '1 پیشکش',
      zero: 'ابھی کوئی پیشکش نہیں',
    );
    return '$_temp0';
  }

  @override
  String get noOffersYet =>
      'ابھی کسی نے پیشکش نہیں دی۔ آس پاس کے وہ لوگ جو یہ کام کرتے ہیں، اسے دیکھیں گے۔';

  @override
  String get chooseThisWorker => 'منتخب کریں';

  @override
  String get chosen => 'منتخب';

  @override
  String get notChosen => 'منتخب نہیں';

  @override
  String get fareLocked =>
      'منتخب کرنے کے بعد کرایہ طے ہو جائے گا۔ پھر اسے بدلا نہیں جا سکتا۔';

  @override
  String confirmChoose(String amount) {
    return 'اس شخص کو $amount پر منتخب کریں؟';
  }

  @override
  String get cannotBidOwnJob => 'یہ آپ کا اپنا کام ہے۔';

  @override
  String get cannotBidAccepted => 'یہ کام کسی کو دیا جا چکا ہے۔';

  @override
  String get offerWithdrawn => 'واپس لے لی';

  @override
  String get cancel => 'منسوخ کریں';

  @override
  String get statusOpen => 'پیشکشیں لی جا رہی ہیں';

  @override
  String get statusAccepted => 'کام کرنے والا منتخب';

  @override
  String get statusInProgress => 'کام جاری ہے';

  @override
  String get statusCompleted => 'مکمل';

  @override
  String get statusCancelled => 'منسوخ';

  @override
  String get statusExpired => 'اب فہرست میں نہیں';

  @override
  String get confirmArrival => 'وہ پہنچ گئے ہیں';

  @override
  String get markComplete => 'کام مکمل کریں';

  @override
  String get cancelJob => 'یہ کام منسوخ کریں';

  @override
  String get cancelJobExplanation =>
      'دوسرے شخص کو بتا دیا جائے گا۔ یہ واپس نہیں ہو سکتا۔';

  @override
  String get exactLocationShown =>
      'یہ ٹھیک جگہ ہے، کیونکہ آپ دونوں مل کر کام کر رہے ہیں۔';

  @override
  String get jobFinished => 'یہ کام مکمل ہو چکا ہے۔';

  @override
  String get jobCalledOff => 'یہ کام منسوخ کر دیا گیا تھا۔';

  @override
  String get jobExpired => 'کوئی منتخب نہیں ہوا، اس لیے یہ اب فہرست میں نہیں۔';

  @override
  String get navWallet => 'بٹوہ';

  @override
  String get walletBalance => 'بیلنس';

  @override
  String get walletTopUp => 'ٹوکن ڈالے';

  @override
  String get walletCommission => 'کمیشن';

  @override
  String get walletFirstJobCredit => 'پہلے کام کی رعایت';

  @override
  String get walletLoyaltyBonus => 'وفاداری بونس';

  @override
  String get walletCancellationPenalty => 'منسوخی کی کٹوتی';

  @override
  String get walletExplanation =>
      'کام مکمل ہونے پر ٹرسٹ ہائر طے شدہ کرائے کا 5% لیتا ہے۔ ٹوکن اصلی پیسے نہیں ہیں۔';

  @override
  String walletInDebt(String amount) {
    return 'آپ پر $amount واجب ہیں۔ اکاؤنٹ رکنے سے پہلے آپ ایک اور کام لے سکتے ہیں۔';
  }

  @override
  String get walletLocked =>
      'جب تک آپ واجبات ادا نہیں کرتے، آپ کا اکاؤنٹ رکا ہوا ہے۔ کام دوبارہ شروع کرنے کے لیے ٹوکن ڈالیں۔';

  @override
  String get walletEmpty =>
      'ابھی کچھ نہیں ہوا۔ آپ کے پہلے کام کا کمیشن یہاں نظر آئے گا۔';

  @override
  String get topUpTitle => 'ٹوکن شامل کریں';

  @override
  String get topUpNotReal =>
      'یہ صرف نمونہ ہے۔ کوئی اصلی رقم نہیں لی جاتی اور نہ کارڈ کی تفصیل مانگی جاتی ہے۔';

  @override
  String topUpConfirm(String amount) {
    return '$amount شامل کریں';
  }

  @override
  String topUpDone(String amount) {
    return '$amount آپ کے بٹوے میں شامل ہو گئے۔';
  }

  @override
  String loyaltyProgress(String amount) {
    return 'مزید $amount ڈالنے پر 1,000 ٹوکن بونس ملے گا۔';
  }

  @override
  String firstJobCreditWaiting(String amount) {
    return 'آپ کے پہلے کام کا کمیشن $amount تک معاف ہے۔';
  }

  @override
  String get rateThisJob => 'کام کیسا رہا؟';

  @override
  String get rateWorker => 'کام کرنے والے کو درجہ دیں';

  @override
  String get rateHirer => 'کام دینے والے کو درجہ دیں';

  @override
  String get rateWorkerPublic => 'یہ اُن کے پروفائل پر دکھایا جاتا ہے۔';

  @override
  String get rateNoteHint => 'کچھ بتانا ہو تو لکھیں (ضروری نہیں)';

  @override
  String get sendRating => 'بھیجیں';

  @override
  String get ratingThanks => 'شکریہ۔';

  @override
  String starsChosen(int count) {
    return '5 میں سے $count';
  }

  @override
  String get alreadyRated => 'آپ اس کام کو درجہ دے چکے ہیں۔';

  @override
  String get workerStanding => 'اُن کا ریکارڈ';

  @override
  String jobsCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count کام مکمل',
      one: '1 کام مکمل',
      zero: 'ابھی کوئی کام مکمل نہیں',
    );
    return '$_temp0';
  }

  @override
  String averageFare(String amount) {
    return 'عام طور پر تقریباً $amount لیتے ہیں';
  }

  @override
  String get notRatedYet => 'ابھی کوئی درجہ نہیں';

  @override
  String get newToTrustHire => 'ٹرسٹ ہائر پر نئے ہیں';

  @override
  String get factRating => 'درجہ';

  @override
  String get factJobsFinished => 'مکمل کام';

  @override
  String get factUsualFare => 'عام کرایہ';

  @override
  String get accountYou => 'آپ';

  @override
  String get accountYouHelp => 'وہ اکاؤنٹ جس سے اس فون پر شروع ہوا';

  @override
  String get logIn => 'لاگ اِن کریں';

  @override
  String get logOut => 'لاگ آؤٹ کریں';

  @override
  String get notLoggedIn => 'لاگ اِن نہیں';

  @override
  String get guestHelp =>
      'آپ Trust Hire مہمان کے طور پر استعمال کر رہے ہیں۔ آپ جو کچھ کرتے ہیں وہ اسی فون پر رہتا ہے۔';

  @override
  String get logInTitle => 'لاگ اِن';

  @override
  String get logInExplain =>
      'پاس ورڈ سے سائن اِن بعد میں آئے گا۔ ابھی کے لیے چنیں کہ کون بننا ہے: ایک کے طور پر کام لگائیں، دوسرے کے طور پر پیشکش کریں، اور ایک ہی کام کے دونوں رخ دیکھیں۔';

  @override
  String loggedInAs(String name) {
    return '$name کے طور پر لاگ اِن';
  }

  @override
  String get loggedOutNote => 'لاگ آؤٹ ہو گئے۔ آپ اس فون پر مہمان ہیں۔';

  @override
  String accountPostings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count کام لگائے',
      one: '1 کام لگایا',
      zero: 'کوئی کام نہیں لگایا',
    );
    return '$_temp0';
  }

  @override
  String get yourStanding => 'آپ کا ریکارڈ';

  @override
  String get offersTab => 'پیشکشیں';

  @override
  String get noOffers => 'ابھی کوئی پیشکش نہیں';

  @override
  String get noOffersMessage =>
      'کوئی کام کھولیں اور اپنی قیمت بتائیں۔ آپ کی پیشکشیں یہاں نظر آئیں گی۔';

  @override
  String get offerWaiting => 'انتظار میں';

  @override
  String get offerNotChosen => 'منتخب نہیں ہوئی';

  @override
  String get acceptBooking => 'یہ بکنگ قبول کریں';

  @override
  String get declineBooking => 'انکار کریں';

  @override
  String get declineBookingTitle => 'یہ بکنگ مسترد کریں؟';

  @override
  String get declineBookingExplanation =>
      'بک کرنے والے کو بتا دیا جائے گا اور وہ کسی اور کو بک کر سکتے ہیں۔ انکار پر کوئی رقم نہیں کٹتی۔';

  @override
  String get bookingRequest => 'براہِ راست آپ سے بک کیا گیا';

  @override
  String get bookingAwaitingWorker => 'کارکن کے قبول کرنے کا انتظار ہے';

  @override
  String get bookedFrom => 'ڈائریکٹری سے بک کیا گیا';

  @override
  String get navUpdates => 'اطلاعات';

  @override
  String get updatesTab => 'اطلاعات';

  @override
  String get updatesTitle => 'کیا ہوا';

  @override
  String get updatesEmpty => 'ابھی کچھ نہیں';

  @override
  String get updatesEmptyMessage =>
      'پیشکشیں، فیصلے اور ادائیگیاں یہاں آتی رہیں گی۔ کام لگائیں یا پیشکش کریں تو سلسلہ شروع ہو گا۔';

  @override
  String updatesNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نئی',
      one: '1 نئی',
    );
    return '$_temp0';
  }

  @override
  String notifOfferReceived(String name, String amount) {
    return '$name نے $amount کی پیشکش کی';
  }

  @override
  String notifOfferAccepted(String amount) {
    return 'آپ کی $amount کی پیشکش قبول ہو گئی';
  }

  @override
  String get notifOfferPassedOver => 'اس کام کے لیے کسی اور کی پیشکش چنی گئی';

  @override
  String get notifJobStarted => 'کام شروع ہو گیا';

  @override
  String get notifJobCompleted => 'کام مکمل ہوا';

  @override
  String notifJobCompletedFare(String amount) {
    return 'کام $amount پر مکمل ہوا';
  }

  @override
  String get notifJobCancelled => 'یہ کام منسوخ کر دیا گیا';

  @override
  String get notifJobExpired => 'آپ کے کام کا وقت گزر گیا اور کوئی نہیں ملا';

  @override
  String notifRatingReceived(int stars) {
    return 'آپ کو 5 میں سے $stars ملے';
  }

  @override
  String notifCommissionCharged(String amount) {
    return '$amount کمیشن وصول کیا گیا';
  }

  @override
  String notifWalletCredited(String amount) {
    return 'آپ کے بٹوے میں $amount شامل ہوئے';
  }

  @override
  String get notifWalletLocked => 'جب تک بقایا ادا نہیں ہوتا، پیشکش بند ہے';

  @override
  String get notifSubscriptionExpiring =>
      'آپ کی ڈائریکٹری فہرست جلد ختم ہو رہی ہے';

  @override
  String get notifSubscriptionLapsed =>
      'آپ کی ڈائریکٹری فہرست ختم ہو گئی — اب لوگ آپ کو نہیں ڈھونڈ سکتے';

  @override
  String get notifVerificationApproved => 'آپ کا اکاؤنٹ منظور ہو گیا';

  @override
  String get notifVerificationRejected =>
      'آپ کا اکاؤنٹ معطل کر دیا گیا — شناختی کارڈ اور فون دیکھیں';

  @override
  String get refusalMessageEdited => 'پیغام بھیجنے کے بعد بدلا نہیں جا سکتا۔';

  @override
  String get you => 'آپ';

  @override
  String get messagesTitle => 'پیغامات';

  @override
  String get messagesTab => 'پیغامات';

  @override
  String get threadMessageHint => 'پیغام لکھیں';

  @override
  String get sendMessage => 'بھیجیں';

  @override
  String messageThreadWith(String name) {
    return '$name کے ساتھ';
  }

  @override
  String get messagesEmpty => 'ابھی کوئی پیغام نہیں';

  @override
  String get messagesEmptyMessage =>
      'جو کچھ یہاں طے ہو گا وہ اسی کام کے ساتھ رہے گا، تاکہ دونوں بعد میں دیکھ سکیں۔';

  @override
  String get noThreads => 'ابھی کوئی گفتگو نہیں';

  @override
  String get noThreadsMessage =>
      'کام قبول ہوتے ہی گفتگو کھل جاتی ہے — اسی وقت جب آپ دونوں کو ایک دوسرے کی جگہ ملتی ہے۔';

  @override
  String get messagesNotYetOpen =>
      'جب اس کام کے لیے کوئی چن لیا جائے گا تب پیغامات کھلیں گے۔';

  @override
  String get messagesClosed =>
      'یہ کام ختم ہو چکا، اس لیے گفتگو صرف پڑھی جا سکتی ہے۔';

  @override
  String get messagesNotYours =>
      'یہ گفتگو کام دینے والے اور کام کرنے والے کے درمیان ہے۔';

  @override
  String get messageTooLong => 'یہ بہت لمبا ہے۔ تھوڑا تھوڑا کر کے بھیجیں۔';

  @override
  String get openMessages => 'گفتگو کھولیں';

  @override
  String openMessagesWithCount(int count) {
    return 'گفتگو کھولیں · $count نئے';
  }

  @override
  String notifMessageReceived(String name) {
    return '$name نے آپ کو پیغام بھیجا';
  }

  @override
  String get messageReadReceipt => 'پڑھ لیا';

  @override
  String get messageSentReceipt => 'بھیج دیا';

  @override
  String get navDirectory => 'ڈائریکٹری';

  @override
  String get directoryTitle => 'ماہر بک کریں';

  @override
  String get directoryIntro =>
      'قیمت پہلے سے طے، کوئی مول تول نہیں۔ براہِ راست بک کریں، وہ ہاں یا نہ کہیں گے۔';

  @override
  String get directoryEmpty => 'ابھی یہاں کوئی درج نہیں';

  @override
  String get directoryEmptyMessage =>
      'ڈائریکٹری میں وہ کارکن ہوتے ہیں جو مقررہ قیمت لکھتے ہیں۔ کوئی اور کام دیکھیں، یا نقشے پر کام لگا دیں۔';

  @override
  String get directoryAllWork => 'ہر قسم کا کام';

  @override
  String get searchDirectory => 'نام یا کام سے تلاش کریں';

  @override
  String get directoryOrderLabel => 'ترتیب';

  @override
  String get directoryOrderByName => 'نام کے اعتبار سے';

  @override
  String get directoryOrderByDistance => 'قریب ترین پہلے';

  @override
  String get directoryOrderByPrice => 'سب سے کم قیمت پہلے';

  @override
  String get directoryWithinReach => 'صرف وہ لوگ جو میرے پاس آتے ہیں';

  @override
  String get directoryTravelsToMe => 'میرے پاس آئیں';

  @override
  String get directoryWithinReachOff =>
      'سب دکھائے جا رہے ہیں، وہ بھی جو اتنی دور نہیں آتے۔';

  @override
  String get directoryNoMatch => 'اس سے کچھ نہیں ملا';

  @override
  String get directoryNoMatchMessage =>
      'کم الفاظ آزمائیں، کام کی دوسری قسم دیکھیں، یا \"صرف وہ لوگ جو میرے پاس آتے ہیں\" بند کر دیں۔';

  @override
  String directoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count افراد',
      one: '1 فرد',
      zero: 'کوئی نہیں',
    );
    return '$_temp0';
  }

  @override
  String travelsUpTo(String distance) {
    return '$distance تک آتے ہیں';
  }

  @override
  String get worksRemotely => 'دور سے کام کرتے ہیں';

  @override
  String fromPrice(String amount) {
    return '$amount سے';
  }

  @override
  String get serviceMenu => 'وہ کیا کرتے ہیں';

  @override
  String get credentialsHeading => 'قابلیت اور تجربہ';

  @override
  String get credentialsUnverified =>
      'کارکن کا بتایا ہوا۔ ٹرسٹ ہائر نے اس کی تصدیق نہیں کی۔';

  @override
  String get serviceAreaHeading => 'وہ کہاں کام کرتے ہیں';

  @override
  String serviceAreaRadius(String distance) {
    return '$distance تک جاتے ہیں';
  }

  @override
  String get serviceAreaRemote => 'دور سے کام کرتے ہیں — آنے کی ضرورت نہیں';

  @override
  String get bookThis => 'یہ بک کریں';

  @override
  String bookingTitle(String service) {
    return '$service بک کریں';
  }

  @override
  String get bookingListPrice => 'ان کی قیمت';

  @override
  String get bookingYouPay => 'آپ دیں گے';

  @override
  String bookingSaving(String amount) {
    return 'یہاں بک کرنے پر آپ کے $amount بچے۔';
  }

  @override
  String get bookingDiscountWhy =>
      'ٹرسٹ ہائر اپنی فیس کا آدھا آپ کو واپس دیتا ہے۔ کارکن کو دونوں صورتوں میں اتنا ہی ملتا ہے۔';

  @override
  String get bookingConfirm => 'بکنگ بھیجیں';

  @override
  String bookingSent(String name) {
    return 'بکنگ بھیج دی گئی۔ $name قبول یا مسترد کریں گے۔';
  }

  @override
  String get bookingUnavailable =>
      'یہ فہرست بدل گئی ہے۔ موجودہ قیمتیں دیکھنے کے لیے دوبارہ کھولیں۔';

  @override
  String get myListing => 'میری ڈائریکٹری فہرست';

  @override
  String myListingSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count خدمات درج ہیں',
      one: '1 خدمت درج ہے',
      zero: 'کچھ درج نہیں',
    );
    return '$_temp0';
  }

  @override
  String get premiumHeading => 'ڈائریکٹری میں نظر آئیں';

  @override
  String get premiumPitch =>
      'لوگ ڈائریکٹری میں ڈھونڈ کر آپ کو آپ ہی کی قیمت پر بک کرتے ہیں — بولی نہیں۔ اس کے لیے سبسکرپشن ہے۔';

  @override
  String premiumActive(String date) {
    return '$date تک درج ہیں';
  }

  @override
  String premiumDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دن باقی',
      one: '1 دن باقی',
      zero: 'آج ختم',
    );
    return '$_temp0';
  }

  @override
  String get premiumLapsed =>
      'آپ کی فہرست ختم ہو گئی۔ پہلے سے بک شدہ کام پر اثر نہیں پڑا، اور آپ پہلے کی طرح بولی دے سکتے ہیں۔';

  @override
  String get premiumMonthly => 'ماہانہ';

  @override
  String get premiumYearly => 'سالانہ';

  @override
  String get premiumSimulated =>
      'کوئی رقم نہیں کٹتی۔ یہ نمونہ ہے اور کارڈ کی تفصیل نہیں لیتا۔';

  @override
  String get premiumStarted => 'آپ ڈائریکٹری میں آ گئے۔';

  @override
  String get addService => 'خدمت شامل کریں';

  @override
  String get serviceTitleLabel => 'یہ کیا ہے';

  @override
  String get servicePriceLabel => 'آپ کی قیمت، روپوں میں';

  @override
  String get serviceDescriptionLabel => 'اس کے بارے میں کچھ اور (اختیاری)';

  @override
  String get serviceKindLabel => 'کس قسم کا کام';

  @override
  String get saveService => 'شامل کریں';

  @override
  String get removeService => 'ہٹا دیں';

  @override
  String get noServicesYet => 'ابھی کچھ درج نہیں';

  @override
  String get noServicesYetMessage =>
      'لکھیں کہ آپ کیا کرتے ہیں اور کتنے لیتے ہیں۔ لوگ اسی قیمت پر بک کریں گے۔';

  @override
  String get addCredential => 'قابلیت شامل کریں';

  @override
  String get credentialTitleLabel => 'یہ کیا ہے';

  @override
  String get credentialIssuerLabel => 'کس نے دی (اختیاری)';

  @override
  String get credentialYearLabel => 'سال (اختیاری)';

  @override
  String get credentialKindQualification => 'قابلیت';

  @override
  String get credentialKindCertification => 'سرٹیفکیٹ';

  @override
  String get credentialKindExperience => 'تجربہ';

  @override
  String get credentialKindMembership => 'رکنیت';

  @override
  String get howFarYouTravel => 'آپ کتنی دور جاتے ہیں';

  @override
  String get remoteOnlyLabel => 'میں دور سے کام کرتا ہوں، سفر نہیں';

  @override
  String get whereYouWorkFrom => 'آپ کہاں سے آتے ہیں';

  @override
  String get whereYouWorkFromHelp =>
      'آپ کا فاصلہ یہیں سے ناپا جاتا ہے۔ صرف علاقہ دکھایا جاتا ہے، پتہ کبھی نہیں۔';

  @override
  String get useMyLocation => 'میری موجودہ جگہ استعمال کریں';

  @override
  String get workFromNotSet =>
      'مقرر نہیں — آپ سب کو نظر آتے ہیں، چاہے وہ کہیں بھی ہوں';

  @override
  String get workFromSet =>
      'مقرر ہو گیا۔ آپ کے دائرے سے دور لوگ آپ کو نہیں دیکھیں گے۔';

  @override
  String get listingNeedsService =>
      'لوگوں کے ڈھونڈنے سے پہلے کم از کم ایک خدمت شامل کریں۔';

  @override
  String get someone => 'کوئی';

  @override
  String get bookingWhatNext =>
      'وہ قبول یا مسترد کریں گے۔ دونوں صورتوں میں کوئی رقم نہیں کٹتی۔';

  @override
  String get walletAdminAdjustment => 'ٹرسٹ ہائر کی طرف سے درستی';

  @override
  String get adminPanel => 'ایڈمن';

  @override
  String adminSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count چیزیں باقی',
      one: '1 چیز باقی',
      zero: 'کچھ باقی نہیں',
    );
    return '$_temp0';
  }

  @override
  String get adminTabUsers => 'صارفین';

  @override
  String get adminTabDisputes => 'تنازعات';

  @override
  String get adminTabJobs => 'کام';

  @override
  String get adminTabLog => 'ریکارڈ';

  @override
  String get adminQueueEmpty => 'دیکھنے کے لیے کچھ نہیں';

  @override
  String get adminQueueEmptyMessage =>
      'نئے اکاؤنٹ یہاں آتے ہیں جب کوئی رجسٹر کرے۔';

  @override
  String get adminApprove => 'منظور کریں';

  @override
  String get adminSuspend => 'معطل کریں';

  @override
  String get adminReinstate => 'بحال کریں';

  @override
  String get statusPending => 'انتظار میں';

  @override
  String get statusApproved => 'منظور شدہ';

  @override
  String get statusSuspended => 'معطل';

  @override
  String get signalCnicOnFile => 'شناختی کارڈ موجود';

  @override
  String get signalCnicMissing => 'شناختی کارڈ نہیں';

  @override
  String get signalCnicShape => 'نمبر درست لگتا ہے';

  @override
  String get signalPhoneVerified => 'فون تصدیق شدہ';

  @override
  String get signalPhoneUnverified => 'فون کی تصدیق نہیں';

  @override
  String get signalSimMismatch => 'سم کا نام شناختی کارڈ سے نہیں ملتا';

  @override
  String get signalCaveat =>
      'یہ صرف امکان کی جانچ ہے، شناخت کی تصدیق نہیں۔ ٹرسٹ ہائر کسی سرکاری ڈیٹابیس میں نہیں دیکھتا۔';

  @override
  String get simMismatchCaveat =>
      'اکثر گھر کے کسی فرد کی سم ہوتی ہے۔ فیصلے سے پہلے دیکھ لیں۔';

  @override
  String get adminOpenCnic => 'شناختی کارڈ کھولیں';

  @override
  String get adminCnicLocked =>
      'شناختی کارڈ صرف اُس وقت کھل سکتا ہے جب اس شخص کے بارے میں کوئی تنازع کھلا ہو۔';

  @override
  String get adminCnicOpened => 'کھول دیا گیا۔ یہ ریکارڈ میں درج ہو گیا ہے۔';

  @override
  String get cnicNumberLabel => 'درج نمبر';

  @override
  String get cnicNameLabel => 'کارڈ پر نام';

  @override
  String get cnicNoPhoto => 'نمونے کے ساتھ کوئی تصویر نہیں بھیجی جاتی۔';

  @override
  String get adminNoDisputes => 'کوئی تنازع نہیں';

  @override
  String get adminNoDisputesMessage =>
      'تنازع کسی کام کے خلاف اٹھایا جاتا ہے۔ یہی شناختی کارڈ کھولنے کی واحد وجہ بھی ہے۔';

  @override
  String disputeAbout(String name) {
    return '$name کے بارے میں';
  }

  @override
  String disputeRaisedBy(String name) {
    return '$name نے اٹھایا';
  }

  @override
  String get disputeOpen => 'کھلا';

  @override
  String get disputeClosed => 'بند';

  @override
  String get adminCloseDispute => 'بند کریں';

  @override
  String get adminAdjustWallet => 'بیلنس درست کریں';

  @override
  String get adminUnlockWallet => 'اکاؤنٹ کھولیں';

  @override
  String adminWalletLocked(String amount) {
    return 'بند ہے — $amount واجب الادا';
  }

  @override
  String adminWalletBalance(String amount) {
    return 'بیلنس $amount';
  }

  @override
  String get adminNoteLabel => 'وجہ (ریکارڈ میں درج ہوگی)';

  @override
  String get adminNoteRequired =>
      'درستی کے لیے وجہ ضروری ہے۔ اسی سے اس کا جائزہ لیا جا سکتا ہے۔';

  @override
  String get adminApply => 'کر دیں';

  @override
  String get adminAmountLabel => 'کتنے ٹوکن، جمع یا منفی';

  @override
  String get adminLogEmpty => 'ابھی کچھ درج نہیں';

  @override
  String get adminLogEmptyMessage =>
      'ہر ایڈمن کارروائی یہاں آتی ہے — کیا، کس کے بارے میں، کیوں اور کب۔';

  @override
  String get adminLogIntro =>
      'ہر ایڈمن کارروائی، پرانی نیچے۔ یہاں کچھ بدلا یا مٹایا نہیں جا سکتا۔';

  @override
  String get actionApproveUser => 'اکاؤنٹ منظور کیا';

  @override
  String get actionSuspendUser => 'اکاؤنٹ معطل کیا';

  @override
  String get actionReinstateUser => 'اکاؤنٹ بحال کیا';

  @override
  String get actionViewCnic => 'شناختی کارڈ کھولا';

  @override
  String get actionAdjustWallet => 'بیلنس درست کیا';

  @override
  String get actionUnlockWallet => 'اکاؤنٹ کھولا';

  @override
  String get actionCancelJob => 'کام منسوخ کیا';

  @override
  String get actionCloseDispute => 'تنازع بند کیا';

  @override
  String get adminJobsIntro =>
      'پلیٹ فارم کے سارے کام، نئے پہلے، اپنی پیشکشوں کے ساتھ۔';

  @override
  String adminOffersOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count پیشکشیں',
      one: '1 پیشکش',
      zero: 'کوئی پیشکش نہیں',
    );
    return '$_temp0';
  }

  @override
  String get accountStaffHelp => 'ٹرسٹ ہائر کا اپنا اکاؤنٹ — ایڈمن پینل';

  @override
  String get adminPanelTile => 'منظوریاں، تنازعات اور ریکارڈ';

  @override
  String get verification => 'تصدیق';

  @override
  String get verificationTile => 'شناختی کارڈ اور فون';

  @override
  String verificationSubtitle(int done) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: 'تینوں مرحلے مکمل',
      two: '3 میں سے 2 مرحلے مکمل',
      one: '3 میں سے 1 مرحلہ مکمل',
      zero: 'ابھی کچھ جمع نہیں کرایا',
    );
    return '$_temp0';
  }

  @override
  String get verificationIntro =>
      'دو چیزیں، اور ان میں سے کوئی بھی شناخت کی تصدیق نہیں۔ ٹرسٹ ہائر صرف یہ دیکھتا ہے کہ شناختی نمبر کی ساخت درست ہے اور فون کوڈ کا جواب دیتا ہے۔ کسی کا ریکارڈ نہیں دیکھا جاتا۔';

  @override
  String get verificationWhyBother =>
      'کام دینے والے دیکھ سکتے ہیں کہ کارکن نے یہ مرحلہ کیا ہے یا نہیں۔ ایپ استعمال کرنے کے لیے یہ ضروری نہیں، اور نہ کرنے سے آپ کے کام چھپتے نہیں۔';

  @override
  String get verifyCnicHeading => 'آپ کا شناختی کارڈ';

  @override
  String get verifyCnicNumber => 'شناختی کارڈ نمبر';

  @override
  String get verifyCnicHint => '13 ہندسے، ڈیش کے ساتھ یا بغیر';

  @override
  String get verifyNameOnCard => 'نام، بالکل جیسے کارڈ پر لکھا ہے';

  @override
  String get verifyDateOfBirth => 'تاریخِ پیدائش';

  @override
  String get verifyChooseDate => 'منتخب کریں';

  @override
  String get verifyCnicPhoto => 'کارڈ کی تصویر';

  @override
  String get verifyCnicPhotoNote =>
      'اس ڈیمو میں کوئی تصویر اپ لوڈ نہیں ہوتی۔ یہ مرحلہ اس لیے موجود ہے کہ اصل ایپ میں تصویر محفوظ ہوتی ہے، اور اسے چھپانا کسی اور ایپ کی تصویر دکھانا ہوتا۔';

  @override
  String get verifyCnicSubmit => 'شناختی کارڈ جمع کریں';

  @override
  String get verifyCnicBadNumber => 'یہ 13 ہندسے نہیں ہیں۔ کچھ محفوظ نہیں ہوا۔';

  @override
  String get verifyCnicDone => 'شناختی کارڈ جمع ہو گیا';

  @override
  String verifyCnicOnFile(String date) {
    return '$date سے ریکارڈ میں';
  }

  @override
  String verifyCnicMasked(String masked) {
    return 'اس طرح محفوظ: $masked';
  }

  @override
  String get verifyCnicMaskExplain =>
      'صرف اتنا رکھا جاتا ہے۔ پورا نمبر اس اسکرین سے آگے نہیں جاتا — ایپ کو اس کی ضرورت نہیں، اور بلا وجہ قومی شناختی نمبر رکھنا مناسب نہیں۔';

  @override
  String get verifyCnicNotPlausible =>
      'کارڈ ریکارڈ میں ہے، مگر خودکار جانچ تصدیق نہ کر سکی۔ کوئی شخص خود دیکھے گا۔';

  @override
  String get verifyCnicPlausible =>
      'نمبر کی ساخت درست ہے، اور کارڈ پر نام اور تاریخِ پیدائش موجود ہیں۔';

  @override
  String get verifyPhoneHeading => 'آپ کا فون';

  @override
  String get verifyPhoneNumber => 'موبائل نمبر';

  @override
  String get verifyPhoneHint => '03xx xxxxxxx';

  @override
  String get verifyPhoneBad => 'یہ پاکستانی موبائل نمبر نہیں ہے۔';

  @override
  String get verifySendCode => 'مجھے کوڈ بھیجیں';

  @override
  String get verifyResendCode => 'دوبارہ بھیجیں';

  @override
  String verifyResendIn(int seconds) {
    return '$seconds سیکنڈ بعد دوبارہ بھیجیں';
  }

  @override
  String get verifyCodeLabel => '6 ہندسوں کا کوڈ';

  @override
  String get verifyCodeSubmit => 'تصدیق کریں';

  @override
  String verifyCodeSentTo(String phone) {
    return '$phone پر بھیجا گیا';
  }

  @override
  String verifyCodeWrong(int left) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: '$left کوششیں باقی',
      one: '1 کوشش باقی',
    );
    return 'یہ کوڈ درست نہیں۔ $_temp0';
  }

  @override
  String get verifyCodeExpired => 'اس کوڈ کی مدت ختم ہو گئی۔ نیا منگوائیں۔';

  @override
  String get verifyCodeSpent => 'بہت زیادہ کوششیں۔ نیا کوڈ منگوائیں۔';

  @override
  String get verifyPhoneDone => 'فون کی تصدیق ہو گئی';

  @override
  String verifyPhoneConfirmedOn(String date) {
    return '$date کو تصدیق ہوئی';
  }

  @override
  String get verifyDemoSms =>
      'اس ڈیمو میں پیغام ایس ایم ایس کے بجائے یہاں دکھایا جاتا ہے';

  @override
  String get verifyDemoSmsWhy =>
      'ابھی کوئی سرور نہیں جہاں سے بھیجا جائے، اس لیے کچھ ڈیوائس سے باہر نہیں جاتا۔ باقی سب کچھ — مدت، کوششیں، دوبارہ منگوانے سے پہلے انتظار — اصل ہے۔';

  @override
  String get verifySimHeading => 'سِم پر نام';

  @override
  String get verifySimMatched =>
      'آپ کے کارڈ کا نام اس اکاؤنٹ کے نام سے ملتا ہے۔';

  @override
  String get verifySimFlagged =>
      'آپ کے کارڈ کا نام اس اکاؤنٹ کے نام سے نہیں ملتا۔ کوئی شخص اسے دیکھے گا — یہ انکار نہیں، اور گھر کے کسی فرد کی سِم استعمال کرنا اس کی عام وجہ ہے۔';

  @override
  String get verifySimNotWired =>
      'اصل جانچ میں نیٹ ورک سے پوچھا جاتا ہے کہ نمبر کس کے نام رجسٹرڈ ہے۔ یہاں وہ سہولت موجود نہیں، اس لیے آپ کے اکاؤنٹ کے نام سے موازنہ کیا جاتا ہے۔';

  @override
  String get verifyLimitNoLookup =>
      'کسی نے نادرا سے نہیں پوچھا کہ یہ کارڈ موجود ہے یا نہیں۔ یہ جانچ دائرۂ کار سے باہر ہے۔';

  @override
  String get verifyLimitPhotoUnreviewed =>
      'آپ کی تصویر نہیں دیکھی گئی، اور اُس وقت تک نہیں دیکھی جائے گی جب تک آپ کے بارے میں کوئی تنازع نہ اٹھے۔';

  @override
  String get verifyLimitSimFlag =>
      'نام کا فرق کسی شخص کے دیکھنے کی وجہ ہے، کسی بات کا ثبوت نہیں۔';

  @override
  String get verifyStatusPending => 'جائزے کا انتظار';

  @override
  String get verifyStatusApproved => 'منظور شدہ';

  @override
  String get verifyStatusSuspended => 'معطل';

  @override
  String get backendSection => 'بیک اینڈ';

  @override
  String get backendExplain =>
      'ابھی کوئی سرور نہیں۔ یہ اس کی جگہ کام کرتا ہے — وہی چیزیں مسترد کرتا ہے جو اصل ڈیٹابیس کرتا، اور اسے بند کیا جا سکتا ہے تاکہ آپ دیکھ سکیں کہ نیٹ ورک نہ ہونے پر کیا ہوتا ہے۔';

  @override
  String get syncSettled => 'سب کچھ محفوظ ہے';

  @override
  String get syncSending => 'بھیجا جا رہا ہے';

  @override
  String get syncOffline => 'کنکشن نہیں — آپ کا کام محفوظ ہے';

  @override
  String get syncNeedsAttention => 'آپ کی توجہ درکار ہے';

  @override
  String syncWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تبدیلیاں باقی',
      one: '1 تبدیلی باقی',
      zero: 'کچھ باقی نہیں',
    );
    return '$_temp0';
  }

  @override
  String get syncNow => 'ابھی سِنک کریں';

  @override
  String get syncPretendOffline => 'فرض کریں کنکشن نہیں ہے';

  @override
  String get syncRefusals => 'وہ تبدیلیاں جو نہیں ہو سکیں';

  @override
  String get syncAcknowledge => 'میں نے پڑھ لیا';

  @override
  String get syncNeverPulled => 'ابھی کچھ نہیں لیا گیا';

  @override
  String syncLastPulled(String when) {
    return 'آخری بار $when کو لیا گیا';
  }

  @override
  String get refusalFareIsLocked =>
      'پیشکش قبول ہوتے وقت اجرت طے ہو گئی تھی، اس لیے اسے بدلا نہیں جا سکا۔';

  @override
  String get refusalWorkerSwapped =>
      'اس کام کے لیے پہلے ہی کسی کو منتخب کیا جا چکا تھا۔';

  @override
  String get refusalOwnJob => 'جو شخص کام پوسٹ کرے وہ خود اسے نہیں لے سکتا۔';

  @override
  String get refusalAnotherOfferWon =>
      'اس کام پر کوئی اور پیشکش پہلے ہی قبول ہو چکی تھی۔';

  @override
  String get refusalOfferMismatch =>
      'یہ پیشکش کام کے ریکارڈ سے میل نہیں کھاتی۔';

  @override
  String get refusalAppendOnly =>
      'یہ اس بات کا ریکارڈ ہے جو ہو چکی۔ اس میں اضافہ ہو سکتا ہے، تبدیلی نہیں۔';

  @override
  String get refusalCommissionCharged =>
      'اس کام کا کمیشن پہلے ہی وصول ہو چکا تھا۔';

  @override
  String get refusalJobNotFinished =>
      'صرف مکمل ہونے والے کام کی درجہ بندی ہو سکتی ہے۔';

  @override
  String get refusalAlreadyRated =>
      'آپ کی طرف سے اس کام کی درجہ بندی پہلے ہو چکی تھی۔';

  @override
  String get refusalChangedElsewhere =>
      'جب آپ آف لائن تھے کسی اور نے یہ بدل دیا، اس لیے آپ کی تبدیلی لاگو نہیں ہوئی۔';

  @override
  String get refusalUnreachable =>
      'یہ ابھی بھیجا نہیں گیا۔ آپ کی ڈیوائس پر محفوظ ہے۔';

  @override
  String get fareAdviceAsk => 'کرایہ تجویز کریں';

  @override
  String get fareAdviceOnDevice =>
      'اسی ڈیوائس پر ملتے جلتے کاموں سے نکالا جاتا ہے۔';

  @override
  String get fareAdviceNeedsTags =>
      'پہلے ایک ٹیگ چنیں، تاکہ موازنے کے لیے کام موجود ہو۔';

  @override
  String fareAdviceRange(String low, String high) {
    return '$low سے $high تک';
  }

  @override
  String fareAdviceSuggested(String amount) {
    return 'تجویز کردہ ابتدائی کرایہ: $amount';
  }

  @override
  String fareAdviceFromAgreed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ملتے جلتے کام کے $count طے شدہ کرایوں سے۔',
      one: 'ملتے جلتے کام کے 1 طے شدہ کرائے سے۔',
    );
    return '$_temp0';
  }

  @override
  String fareAdviceFromAsked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'ابھی کوئی کرایہ طے نہیں ہوا — یہ $count ملازمت دینے والوں کی ابتدائی پیشکش سے ہے۔',
      one:
          'ابھی کوئی کرایہ طے نہیں ہوا — یہ 1 ملازمت دینے والے کی ابتدائی پیشکش سے ہے۔',
    );
    return '$_temp0';
  }

  @override
  String get fareAdviceNothing =>
      'ابھی موازنے کے لیے کوئی ملتا جلتا کام نہیں۔ جو مناسب لگے وہ رکھیں — کاریگر بتا دیں گے اگر نہیں۔';

  @override
  String fareAdviceUse(String amount) {
    return '$amount رکھیں';
  }

  @override
  String get fareAdviceCaveat =>
      'یہ پچھلے کاموں سے تجویز ہے، قیمت نہیں۔ کاریگر پھر بھی اپنی پیشکش کر سکتے ہیں۔';

  @override
  String topUpPayWithStripe(String amount) {
    return '$amount Stripe سے ادا کریں';
  }

  @override
  String get topUpCouldNotOpen => 'ادائیگی کا صفحہ نہیں کھل سکا۔';

  @override
  String get topUpNotMatched =>
      'Stripe کے پاس یہ ادائیگی ہے، مگر یہ اس بٹوے سے میل نہیں کھاتی، اس لیے کچھ شامل نہیں کیا گیا۔';

  @override
  String get refusalPaymentCredited =>
      'یہ ادائیگی پہلے ہی ٹوکن میں بدلی جا چکی تھی۔';

  @override
  String get topUpStripeLinkNotice =>
      'Stripe ٹیسٹ موڈ۔ کوئی اصلی رقم منتقل نہیں ہوتی — کارڈ 4242 4242 4242 4242، کوئی بھی آنے والی تاریخ اور کوئی بھی CVC استعمال کریں، اور “Save my information with Link” کا نشان ہٹا دیں۔ ادائیگی ہوتے ہی Stripe آپ کو یہیں واپس لے آئے گا۔';

  @override
  String get topUpStripeLinkCaveat =>
      'اس سائٹ پر ادائیگی کی تصدیق Stripe کے آپ کو واپس بھیجنے سے ہوتی ہے، کسی سرور کی جانچ سے نہیں۔ بٹوہ ویسے بھی صرف اسی براؤزر میں رہتا ہے۔';

  @override
  String get fareAgreedLabel => 'طے شدہ کرایہ';

  @override
  String get fareOpenToOffers => 'پیشکشیں خوش آمدید';

  @override
  String get profileYourWork => 'آپ کا کام';

  @override
  String get profileThisDemo => 'یہ ڈیمو';

  @override
  String get fareHintAmount => '2,000';

  @override
  String get directoryPriceFrom => 'ابتدائی قیمت';

  @override
  String get walletHistory => 'لین دین';

  @override
  String get walletColumnEntry => 'اندراج';

  @override
  String get walletColumnAmount => 'رقم';

  @override
  String walletBalanceAfter(String amount) {
    return 'بیلنس $amount';
  }

  @override
  String get aiSection => 'AI معاون';

  @override
  String aiExplain(String model) {
    return '$model، جو Trust Hire کے لیے Cloudflare پر چلتا ہے، کرایے کی تجویز سمجھاتا ہے اور کاموں اور کاریگروں کے بارے میں سوالوں کے جواب دیتا ہے۔ جب یہ چالو ہو تو آپ کا سوال اور اس کے لیے ضروری کام کی تفصیل جواب کے لیے وہاں جاتی ہے۔ فون نمبر کبھی نہیں جاتے، کچھ محفوظ نہیں کیا جاتا، اور یہ صرف وہی دکھا سکتا ہے جو ایپ آپ کو پہلے سے دکھاتی ہے۔';
  }

  @override
  String get aiNotInThisBuild =>
      'ایپ کے اس ورژن میں AI نہیں ہے۔ معاون اور کرایے کی تجویز پھر بھی ایپ کے اپنے ڈیٹا سے کام کرتے ہیں۔';

  @override
  String get aiStatusOff => 'بند';

  @override
  String get aiStatusReady => 'چالو';

  @override
  String get aiTurnOn => 'چالو کریں';

  @override
  String get aiTurnOff => 'بند کریں';

  @override
  String get aiTryAgain => 'دوبارہ کوشش کریں';

  @override
  String get aiConsentTitle => 'AI معاون چالو کریں؟';

  @override
  String aiConsentBody(String model) {
    return '$model آپ کو Trust Hire کے لیے Cloudflare پر جواب دیتا ہے۔ آپ کا سوال، اور جواب کے لیے ضروری کام کی تفصیل، وہاں بھیجی جاتی ہے۔ فون نمبر کبھی نہیں بھیجے جاتے، اور کچھ محفوظ نہیں کیا جاتا۔ آپ اسے اپنی پروفائل میں بند کر سکتے ہیں۔';
  }

  @override
  String get aiConsentCancel => 'ابھی نہیں';

  @override
  String aiAnsweredBy(String model) {
    return '$model نے Cloudflare کے ذریعے جواب دیا۔';
  }

  @override
  String aiAnswersHere(String model) {
    return 'یہاں $model Cloudflare کے ذریعے جواب دیتا ہے۔';
  }

  @override
  String get aiAnsweredByWords =>
      'آپ کے الفاظ سے ملایا گیا۔ اس میں کوئی AI شامل نہیں۔';

  @override
  String get assistantTitle => 'ٹرسٹ ہائر سے پوچھیں';

  @override
  String get assistantWelcome => 'آپ کیا تلاش کر رہے ہیں؟';

  @override
  String get assistantIntro =>
      'کام کے بارے میں پوچھیں، یا کسی ایسے شخص کے بارے میں جو کام کر سکے، انگریزی، اردو یا رومن اردو میں۔ جواب وہی ہوتے ہیں جو ایپ آپ کو پہلے سے دکھاتی ہے۔';

  @override
  String get assistantTry => 'آزمائیں';

  @override
  String get assistantExampleJobs => 'میرے قریب رنگ کا کام';

  @override
  String get assistantExampleWiring => 'وائرنگ کون ٹھیک کر سکتا ہے؟';

  @override
  String get assistantExampleCity => 'لاہور میں الیکٹریشن';

  @override
  String get assistantExampleRoman => 'پلمبر چاہیے';

  @override
  String get assistantHint => 'کام یا کاریگروں کے بارے میں پوچھیں';

  @override
  String get assistantSend => 'پوچھیں';

  @override
  String get assistantThinking => 'تلاش ہو رہی ہے';

  @override
  String get assistantAiOffNote =>
      'آپ کے الفاظ سے ملایا جا رہا ہے۔ AI معاون پوچھنے کے وہ انداز بھی سمجھ سکتا ہے جو الفاظ کی فہرست میں نہیں۔';

  @override
  String get assistantAiFailedNote =>
      'AI جواب نہیں دے سکا، اس لیے یہ آپ کے الفاظ سے ملایا گیا۔';

  @override
  String get assistantAiSetAsideNote =>
      'AI کا جواب آپ کے الفاظ سے میل نہیں کھاتا تھا، اس لیے یہ انہی سے ملایا گیا۔';

  @override
  String get assistantAiSlowNote =>
      'AI نے بہت دیر لگائی، اس لیے یہ آپ کے الفاظ سے ملایا گیا۔';

  @override
  String get aiStartFailedNote =>
      'AI ابھی جواب نہیں دے سکا، اس لیے آپ کے الفاظ سے ملایا جا رہا ہے۔';

  @override
  String aiLastProblem(String problem) {
    return 'پچھلی بار کیا خرابی ہوئی: $problem';
  }

  @override
  String get assistantHelp =>
      'میں کھلے کام اور ڈائریکٹری میں لوگ تلاش کر سکتا ہوں۔ آزمائیں: “میرے قریب رنگ کا کام” یا “وائرنگ کون ٹھیک کر سکتا ہے؟”';

  @override
  String get assistantOffTopic =>
      'میں صرف ٹرسٹ ہائر میں مدد کر سکتا ہوں: کام اور کام کرنے والے ڈھونڈنا۔ آزمائیں: “میرے قریب رنگ کا کام”۔';

  @override
  String assistantFoundJobs(int count, String what) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$what: $count کھلے کام۔',
      one: '$what: 1 کھلا کام۔',
    );
    return '$_temp0';
  }

  @override
  String assistantFoundJobsAny(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count کھلے کام۔',
      one: '1 کھلا کام۔',
    );
    return '$_temp0';
  }

  @override
  String assistantNoJobs(String what) {
    return '$what: ابھی آپ تک کوئی کھلا کام نہیں پہنچ رہا۔';
  }

  @override
  String get assistantNoJobsAny => 'ابھی کوئی کھلا کام اس سے نہیں ملتا۔';

  @override
  String assistantFoundVoiceJobs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'آواز کے پیغام والے $count کھلے کام۔',
      one: 'آواز کے پیغام والا 1 کھلا کام۔',
    );
    return '$_temp0';
  }

  @override
  String get assistantNoVoiceJobs =>
      'آواز کے پیغام والا کوئی کھلا کام ابھی آپ تک نہیں پہنچتا۔';

  @override
  String assistantFoundMyJobs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'آپ کے پوسٹ کیے ہوئے $count کھلے کام۔',
      one: 'آپ کا پوسٹ کیا ہوا 1 کھلا کام۔',
    );
    return '$_temp0';
  }

  @override
  String get assistantNoMyJobs =>
      'آپ کا کوئی کام ابھی کھلا نہیں۔ آپ کے پوسٹ کیے ہوئے سب کام «آپ کے کام» میں ہیں۔';

  @override
  String assistantFoundWorkers(int count, String what) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$what: $count افراد، بہترین ریکارڈ پہلے۔',
      one: '$what: 1 فرد، بہترین ریکارڈ پہلے۔',
    );
    return '$_temp0';
  }

  @override
  String assistantFoundWorkersAny(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ڈائریکٹری میں $count افراد، بہترین ریکارڈ پہلے۔',
      one: 'ڈائریکٹری میں 1 فرد، بہترین ریکارڈ پہلے۔',
    );
    return '$_temp0';
  }

  @override
  String assistantNoWorkers(String what) {
    return '$what: ابھی ڈائریکٹری میں آپ کے قریب کوئی نہیں۔';
  }

  @override
  String get assistantNoWorkersAny =>
      'ابھی ڈائریکٹری میں کوئی اس سے نہیں ملتا۔';

  @override
  String assistantAddTrade(String trades) {
    return 'یہ کام آپ تک تبھی پہنچتے ہیں جب $trades آپ کے ہنر میں شامل ہو۔ اسے پروفائل میں، میرے کام کے تحت شامل کریں۔';
  }

  @override
  String fareAdviceByAi(String model) {
    return '$model Cloudflare کے ذریعے وضاحت کرے گا۔';
  }

  @override
  String get fareAdviceTurnOnAi => 'AI معاون سے وضاحت کروائیں';

  @override
  String fareAdviceAsking(String model) {
    return '$model سے پوچھا جا رہا ہے۔ اس میں چند سیکنڈ لگتے ہیں۔';
  }

  @override
  String fareAdviceReasoningBy(String model) {
    return '$model کے مطابق وجہ:';
  }

  @override
  String get fareAdviceClamped =>
      'AI کا اندازہ ملتے جلتے کام کے کرایوں سے بہت مختلف تھا، اس لیے اسے حد کے اندر لایا گیا ہے۔';

  @override
  String get fareAiFellBack =>
      'AI جواب نہیں دے سکا، اس لیے یہ ملتے جلتے کاموں سے نکالا گیا ہے۔';

  @override
  String get fareAiFellBackSlow =>
      'AI نے بہت دیر لگائی، اس لیے یہ ملتے جلتے کاموں سے نکالا گیا ہے۔';

  @override
  String get fareAiSetAside =>
      'AI کا اندازہ ملتے جلتے کاموں پر مبنی نہیں تھا، اس لیے یہ انہی سے نکالا گیا ہے۔';

  @override
  String get workNearYou => 'آپ کے قریب کام';

  @override
  String get boardTrade => 'کام کی قسم';

  @override
  String get boardJobs => 'کام';

  @override
  String get boardFares => 'کرایے';

  @override
  String nearestAt(String distance) {
    return 'قریب ترین $distance';
  }

  @override
  String get boardHint => 'صرف اس کے کام دیکھنے کے لیے کام کی قسم پر ٹیپ کریں۔';

  @override
  String boardShowing(String trade) {
    return 'صرف $trade دکھایا جا رہا ہے۔ سب کے لیے دوبارہ ٹیپ کریں۔';
  }

  @override
  String fareRange(String low, String high) {
    return '$low–$high';
  }

  @override
  String boardShowAll(int count) {
    return 'تمام $count اقسام دکھائیں';
  }

  @override
  String get boardShowFewer => 'کم دکھائیں';

  @override
  String boardHiddenJobs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'آپ کے قریب $count اور کاموں کے لیے ہنر درکار ہے',
      one: 'آپ کے قریب 1 اور کام کے لیے ہنر درکار ہے',
    );
    return '$_temp0';
  }

  @override
  String get jobsNearYouTab => 'آپ کے قریب';

  @override
  String get settingsSummary => 'ظاہری شکل، زبان، AI معاون، ڈیمو';

  @override
  String get detailFromYou => 'آپ سے فاصلہ';

  @override
  String get chatNotPhoneNote =>
      'پیشکش قبول ہونے پر گفتگو کھلتی ہے، اس لیے پہلے سے کوئی فون نمبر نہیں دینا پڑتا۔';

  @override
  String get chatOpensOnAccept =>
      'کام دینے والا آپ کی پیشکش قبول کرے تو گفتگو کھل جائے گی۔';

  @override
  String get statusSubmitted => 'تصدیق کا انتظار';

  @override
  String get submitWork => 'کام جمع کروائیں';

  @override
  String get taskCompleted => 'کام ہو گیا';

  @override
  String get submitNoteHint => 'کیے گئے کام کے بارے میں کچھ لکھیں (ضروری نہیں)';

  @override
  String get submitPhotoHint => 'ثبوت کی تصویر (ضروری نہیں)';

  @override
  String get submittedForHirer =>
      'کام کرنے والے کے مطابق کام ہو گیا ہے۔ دیکھ لیں، پھر \"کام مکمل کریں\" دبائیں۔';

  @override
  String get submittedForWorker =>
      'بھیج دیا گیا۔ کام دینے والے کی تصدیق کا انتظار ہے۔';

  @override
  String get notifWorkSubmitted => 'کام جمع ہو گیا ہے۔ دیکھ کر مکمل کریں۔';

  @override
  String get messagesFinished =>
      'یہ کام مکمل ہو چکا۔ گفتگو صرف پڑھی جا سکتی ہے۔';

  @override
  String get rateHirerPublic =>
      'کام کرنے والے آپ کے کام دیکھتے وقت یہ ریٹنگ دیکھتے ہیں۔';

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count آراء',
      one: '1 رائے',
    );
    return '$_temp0';
  }

  @override
  String get hirerRating => 'ان کی ریٹنگ';

  @override
  String get arrivalPinGive => 'یہ کوڈ کارکن کو دیں';

  @override
  String arrivalPinExpiresIn(String time) {
    return '$time میں ختم ہو جائے گا';
  }

  @override
  String get arrivalPinNew => 'نیا کوڈ';

  @override
  String get arrivalPinExpired => 'کوڈ کی مدت ختم ہو گئی';

  @override
  String get arrivalPinWorkerWaiting =>
      'آپ کی آمد کی تصدیق ہو گئی ہے۔ کام شروع کرنے کے لیے ان سے کوڈ پوچھیں۔';

  @override
  String get arrivalPinEnter => 'کوڈ درج کریں';

  @override
  String get arrivalPinEnterTitle => 'کام دینے والے کا کوڈ درج کریں';

  @override
  String get arrivalPinStart => 'کام شروع کریں';

  @override
  String get arrivalPinDelete => 'مٹائیں';

  @override
  String arrivalPinWrong(int left) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: 'غلط کوڈ۔ $left کوششیں باقی ہیں',
      one: 'غلط کوڈ۔ 1 کوشش باقی ہے',
    );
    return '$_temp0';
  }

  @override
  String arrivalPinLocked(String time) {
    return 'بہت زیادہ کوششیں۔ $time بعد دوبارہ کوشش کریں';
  }
}
