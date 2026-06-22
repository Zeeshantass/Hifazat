class AppStrings {
  final bool isUrdu;
  const AppStrings(this.isUrdu);

  String get appName => isUrdu ? 'حفاظت' : 'Hifazat';
  String get appTagline =>
      isUrdu ? 'پاکستان کی موسمی حفاظت' : 'Pakistan Climate Safety';
  String get languageToggle => isUrdu ? 'English' : 'اردو';

  // Location
  String get setLocation => isUrdu ? 'مقام مقرر کریں' : 'Set location';
  String get changeLocation => isUrdu ? 'مقام تبدیل کریں' : 'Change location';
  String get searchCity =>
      isUrdu ? 'شہر یا قصبہ تلاش کریں' : 'Search city or town';
  String get searchHint =>
      isUrdu ? 'مثلاً: کراچی، لاہور، اسلام آباد' : 'e.g. Karachi, Lahore, Islamabad';
  String get noResults => isUrdu ? 'کوئی نتیجہ نہیں ملا' : 'No results found';
  String get tapToSetLocation =>
      isUrdu ? 'اپنا مقام مقرر کریں' : 'Set your location to see alerts';

  // Status
  String get loading => isUrdu ? 'لوڈ ہو رہا ہے…' : 'Loading…';
  String get errorLabel => isUrdu ? 'خرابی' : 'Error';
  String get retry => isUrdu ? 'دوبارہ کوشش کریں' : 'Retry';
  String get networkError =>
      isUrdu ? 'انٹرنیٹ کنیکشن چیک کریں' : 'Check your internet connection';
  String get lastUpdated => isUrdu ? 'آخری اپڈیٹ' : 'Last updated';

  // Hazard names
  String get weather => isUrdu ? 'موسم' : 'Weather';
  String get airQuality => isUrdu ? 'فضائی معیار' : 'Air Quality';
  String get heat => isUrdu ? 'گرمی' : 'Heat';
  String get flood => isUrdu ? 'سیلاب' : 'Flood';
  String get drought => isUrdu ? 'خشک سالی' : 'Drought / Water';
  String get comingSoon => isUrdu ? 'اگلے مرحلے میں' : 'Coming soon';

  // Weather card
  String get temperature => isUrdu ? 'درجہ حرارت' : 'Temperature';
  String get feelsLike => isUrdu ? 'محسوس' : 'Feels like';

  // Disclaimer — Rule 1: must appear on every hazard section
  String get disclaimerLine1 => isUrdu
      ? '⚠️ یہ سرکاری انتباہات کا متبادل نہیں۔'
      : '⚠️ Not a substitute for official warnings.';
  String get pmdLabel => 'PMD';
  String get ndmaLabel => 'NDMA / PDMA';

  // Attribution — required by Open-Meteo CC BY 4.0
  String get dataFrom => isUrdu ? 'ڈیٹا:' : 'Data:';
  String get openMeteoAttribution => 'Open-Meteo.com (CC BY 4.0)';

  // Voice / share
  String get readAloud => isUrdu ? 'آواز سنیں' : 'Read aloud';
  String get share => isUrdu ? 'شیئر کریں' : 'Share';
  String get urduVoiceUnavailable =>
      isUrdu
          ? 'اردو آواز دستیاب نہیں — انگریزی میں پڑھ رہے ہیں'
          : 'Urdu voice not installed — reading in English';

  // Navigation
  String get guide => isUrdu ? 'بچاؤ کی تیاری' : 'Be Prepared Guide';
  String get about => isUrdu ? 'بارے میں' : 'About & Data Sources';

  // Cache / offline
  String get cachedData => isUrdu ? '⚠️ محفوظ ڈیٹا' : '⚠️ Cached data';
  String get offlineMode =>
      isUrdu ? 'انٹرنیٹ نہیں — آخری ڈیٹا دکھایا جا رہا ہے' : 'Offline — showing last saved data';

  // Helpers
  String tempC(double c) => '${c.round()}°C';
  String feelsLikeStr(double c) =>
      '${isUrdu ? "محسوس" : "Feels like"}: ${c.round()}°C';
  String updatedAt(String time) =>
      isUrdu ? 'آخری اپڈیٹ: $time' : 'Updated: $time';
}
