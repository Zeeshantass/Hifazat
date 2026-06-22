import 'package:flutter/material.dart';

class GuideItem {
  final String en;
  final String ur;
  const GuideItem({required this.en, required this.ur});
}

class GuideSection {
  final String id;
  final IconData icon;
  final String titleEn;
  final String titleUr;
  final List<GuideItem> items;
  const GuideSection({
    required this.id,
    required this.icon,
    required this.titleEn,
    required this.titleUr,
    required this.items,
  });
}

class PreparedGuideContent {
  static List<GuideSection> all() => [_bag, _flood, _heat, _smog, _shelter];

  static const _bag = GuideSection(
    id: 'bag',
    icon: Icons.backpack_outlined,
    titleEn: 'Emergency Bag',
    titleUr: 'ہنگامی تھیلا',
    items: [
      GuideItem(en: 'Water: 3 litres per person per day, at least 3 days supply', ur: 'پانی: فی شخص 3 لیٹر یومیہ، کم از کم 3 دن'),
      GuideItem(en: 'Non-perishable food for 3 days (biscuits, canned food, dry fruit)', ur: '3 دن کا خشک یا ڈبہ بند کھانا'),
      GuideItem(en: 'First aid kit with personal prescription medicines', ur: 'ابتدائی طبی امداد کا ڈبہ اور اپنی ادویات'),
      GuideItem(en: 'Copies of ID cards and documents in a waterproof bag', ur: 'شناختی کاغذات واٹر پروف تھیلے میں'),
      GuideItem(en: 'Torch or phone with a fully-charged power bank', ur: 'ٹارچ یا چارج شدہ پاور بینک'),
      GuideItem(en: 'Cash — ATMs and card machines may stop working', ur: 'نقد رقم — بینک بند ہو سکتے ہیں'),
      GuideItem(en: 'Warm blanket and extra clothes for each family member', ur: 'ہر فرد کے لیے کمبل اور اضافی کپڑے'),
      GuideItem(en: 'Whistle to signal for help if trapped', ur: 'پھنسنے پر مدد کے لیے سیٹی'),
      GuideItem(en: 'N95 masks — for smog or dust emergencies', ur: 'N95 ماسک — سموگ یا دھول کی صورت میں'),
      GuideItem(en: 'NDMA Helpline 1700 and local rescue number 1122 saved in phone', ur: 'NDMA 1700 اور ریسکیو 1122 فون میں محفوظ'),
    ],
  );

  static const _flood = GuideSection(
    id: 'flood',
    icon: Icons.water,
    titleEn: 'Family Flood Plan',
    titleUr: 'خاندانی سیلاب منصوبہ',
    items: [
      GuideItem(en: 'Identify your escape route to high ground NOW — before flooding starts', ur: 'ابھی اپنا فرار کا راستہ اونچی جگہ کی طرف طے کریں'),
      GuideItem(en: 'Agree on a family meeting point: mosque, school, or elevated building', ur: 'ملنے کی جگہ طے کریں: مسجد، اسکول یا اونچی عمارت'),
      GuideItem(en: 'Turn off electricity at the mains before water reaches your home', ur: 'پانی آنے سے پہلے مرکزی بجلی بند کریں'),
      GuideItem(en: 'NEVER walk through floodwater — 15 cm of water can knock you down', ur: 'سیلابی پانی میں کبھی نہ چلیں — 15 سینٹی میٹر بھی خطرناک ہے'),
      GuideItem(en: 'NEVER drive through flooded roads, even if the water looks shallow', ur: 'سیلابی سڑکوں پر گاڑی کبھی نہ چلائیں'),
      GuideItem(en: 'If water enters home, move to the highest floor and signal for help', ur: 'پانی آئے تو اوپری منزل پر جائیں اور مدد کے لیے اشارہ کریں'),
      GuideItem(en: 'Alert elderly, disabled, and sick neighbours — help them evacuate', ur: 'بزرگوں، معذوروں اور بیماروں کو خبردار کریں اور مدد کریں'),
      GuideItem(en: 'Do not return home until authorities declare it safe', ur: 'جب تک حکام اجازت نہ دیں، گھر واپس نہ جائیں'),
    ],
  );

  static const _heat = GuideSection(
    id: 'heat',
    icon: Icons.local_hospital_outlined,
    titleEn: 'Heatstroke First Aid',
    titleUr: 'لو لگنے کا ابتدائی علاج',
    items: [
      GuideItem(en: 'RECOGNIZE: hot red skin, no sweating, confusion, fast pulse, very high temperature', ur: 'پہچانیں: گرم سرخ جلد، پسینہ نہیں، بے ہوشی، تیز نبض'),
      GuideItem(en: 'MOVE: take the person to shade or a cool area immediately', ur: 'فوری سائے یا ٹھنڈی جگہ لے جائیں'),
      GuideItem(en: 'COOL: wet cloths on skin, fan the person, ice packs on neck, armpits, and groin', ur: 'گیلا کپڑا لگائیں، پنکھا کریں، گردن، بغل اور ران پر برف رکھیں'),
      GuideItem(en: 'HYDRATE: give water if the person is conscious and can swallow', ur: 'ہوش میں ہو تو پانی پلائیں'),
      GuideItem(en: 'DO NOT give aspirin or paracetamol — it can worsen heatstroke', ur: 'اسپرین یا پیراسیٹامول نہ دیں — لو میں نقصاندہ'),
      GuideItem(en: 'CALL 1122 or emergency if unconscious, confused, or symptoms worsen', ur: '1122 یا ایمرجنسی کال کریں اگر بے ہوش ہو یا حالت بگڑے'),
      GuideItem(en: 'This is LIFE-THREATENING — act within the first few minutes', ur: 'یہ جان لیوا ہنگامی صورت ہے — پہلے چند منٹ اہم ہیں'),
    ],
  );

  static const _smog = GuideSection(
    id: 'smog',
    icon: Icons.air,
    titleEn: 'Smog Precautions',
    titleUr: 'سموگ سے بچاؤ',
    items: [
      GuideItem(en: 'Stay indoors and keep windows and doors closed during poor air quality', ur: 'خراب فضائی معیار میں گھر میں رہیں، کھڑکیاں بند رکھیں'),
      GuideItem(en: 'Wear an N95 mask outdoors — a surgical mask is NOT enough', ur: 'باہر N95 ماسک پہنیں — سرجیکل ماسک کافی نہیں'),
      GuideItem(en: 'Keep children, elderly, and people with asthma or heart disease indoors', ur: 'بچوں، بزرگوں اور سانس/دل کے مریضوں کو گھر میں رکھیں'),
      GuideItem(en: 'Avoid physical activity outdoors, especially 7 am – 12 pm', ur: 'خاص کر صبح 7 سے دوپہر 12 بجے باہر ورزش نہ کریں'),
      GuideItem(en: 'Do not burn wood, crop residue, garbage, or plastic', ur: 'لکڑی، فصل کی باقیات، کوڑا یا پلاسٹک نہ جلائیں'),
      GuideItem(en: 'Keep asthma inhalers and breathing medicines within reach', ur: 'انہیلر اور سانس کی ادویات قریب رکھیں'),
      GuideItem(en: 'Check Hifazat AQI every morning before leaving home', ur: 'گھر سے نکلنے سے پہلے حفاظت پر AQI چیک کریں'),
    ],
  );

  static const _shelter = GuideSection(
    id: 'shelter',
    icon: Icons.terrain,
    titleEn: 'Finding High Ground & Shelter',
    titleUr: 'اونچی جگہ اور پناہ گاہ',
    items: [
      GuideItem(en: 'Identify the highest points near your home NOW: hilltops, multi-story buildings, elevated roads', ur: 'ابھی قریب کی اونچی جگہیں پہچانیں: پہاڑی، کثیر منزلہ عمارت، اونچی سڑک'),
      GuideItem(en: 'Leave immediately when warned — do not wait for water to arrive', ur: 'انتباہ ملتے ہی نکلیں — پانی کا انتظار نہ کریں'),
      GuideItem(en: 'Go on foot if roads are flooded — never drive through water', ur: 'سیلابی سڑکوں پر پیدل جائیں — گاڑی میں پانی پار مت کریں'),
      GuideItem(en: 'Your nearest shelters: mosque, school, or government building on high ground', ur: 'قریبی پناہ گاہ: اونچائی پر مسجد، اسکول یا سرکاری عمارت'),
      GuideItem(en: 'Take your emergency bag, medicines, and all family members including pets', ur: 'ہنگامی تھیلا، ادویات اور سب خاندان (جانوروں سمیت) لے جائیں'),
      GuideItem(en: 'Call NDMA Helpline 1700 if you need rescue or are trapped', ur: 'پھنسے ہوں یا بچاؤ درکار ہو تو NDMA 1700 کال کریں'),
    ],
  );
}
