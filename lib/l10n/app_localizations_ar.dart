// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'الوصفات';

  @override
  String get tabRecipes => 'الوصفات';

  @override
  String get tabFavourites => 'المفضلة';

  @override
  String get tabSettings => 'الإعدادات';

  @override
  String get searchHint => 'ابحث عن وصفة أو مطبخ أو وسم';

  @override
  String get clearSearch => 'مسح البحث';

  @override
  String get filterByIngredients => 'التصفية حسب المكونات';

  @override
  String get ingredientInputHint => 'أضف مكونًا، مثل garlic';

  @override
  String get add => 'إضافة';

  @override
  String get done => 'تم';

  @override
  String get clearFilters => 'مسح التصفية';

  @override
  String get matchAllNote => 'يجب أن تحتوي الوصفة على كل المكونات المدرجة.';

  @override
  String get noResultsTitle => 'لا توجد وصفات مطابقة';

  @override
  String get noResultsBody => 'جرّب حذف كلمة من البحث أو مكونًا من التصفية.';

  @override
  String get favouritesEmptyTitle => 'لا توجد مفضلة بعد';

  @override
  String get favouritesEmptyBody =>
      'اضغط على القلب في أي وصفة لحفظها على هذا الجهاز.';

  @override
  String get retry => 'حاول مرة أخرى';

  @override
  String staleBanner(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'تعذّر الوصول إلى الخادم. تُعرض الوصفات المحفوظة بتاريخ $dateString.';
  }

  @override
  String get errNetwork => 'لا يوجد اتصال بالإنترنت.';

  @override
  String errServer(int code) {
    return 'حدثت مشكلة في خادم الوصفات (الرمز $code).';
  }

  @override
  String get errRateLimited => 'طلبات كثيرة جدًا. انتظر قليلًا ثم حاول مجددًا.';

  @override
  String get errNotFound => 'هذه الوصفة غير موجودة.';

  @override
  String get errUnexpected => 'تعذّرت قراءة بيانات الوصفة.';

  @override
  String get prepTime => 'التحضير';

  @override
  String get cookTime => 'الطهي';

  @override
  String get totalTime => 'الإجمالي';

  @override
  String get servings => 'عدد الحصص';

  @override
  String get difficulty => 'الصعوبة';

  @override
  String get calories => 'السعرات';

  @override
  String kcalPerServing(int count) {
    return '$count سعرة';
  }

  @override
  String minutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دقيقة',
      few: '$count دقائق',
      two: 'دقيقتان',
      one: 'دقيقة',
    );
    return '$_temp0';
  }

  @override
  String get difficultyEasy => 'سهلة';

  @override
  String get difficultyMedium => 'متوسطة';

  @override
  String get difficultyHard => 'صعبة';

  @override
  String get ingredients => 'المكونات';

  @override
  String get instructions => 'طريقة التحضير';

  @override
  String get addToFavourites => 'إضافة إلى المفضلة';

  @override
  String get removeFromFavourites => 'إزالة من المفضلة';

  @override
  String get language => 'اللغة';

  @override
  String get theme => 'المظهر';

  @override
  String get themeSystem => 'حسب النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get contentLanguageNote =>
      'محتوى الوصفات يأتي من الخادم بالإنجليزية فقط.';
}
