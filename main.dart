import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

// معرّف إعلان تجريبي من Google. غيّره بمعرّفك قبل النشر فقط.
const bannerId = 'ca-app-pub-3940256099942544/6300978111';

const interId = 'ca-app-pub-3940256099942544/1033173712'; // تجريبي
final notes = FlutterLocalNotificationsPlugin();
late SharedPreferences prefs;

final adsReady = ValueNotifier<bool>(false);

Future<void> startAds() async {
  if (!adsReady.value && await ConsentInformation.instance.canRequestAds()) {
    await MobileAds.instance.initialize();
    adsReady.value = true;
  }
}

void gatherConsent() {
  ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => ConsentForm.loadAndShowConsentFormIfRequired((_) => startAds()),
      (_) => startAds());
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  prefs = await SharedPreferences.getInstance();
  await notes.initialize(const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher')));
  if (prefs.getBool('remind') ?? false) await schedule();
  runApp(const App());
  gatherConsent();
}

final lang = ValueNotifier<String>(prefs.getString('lang') ?? '');
String tr(String ar, String en) => lang.value == 'en' ? en : ar;
Future<void> setLang(String v) async {
  await prefs.setString('lang', v);
  lang.value = v;
}

class Ex {
  final int level;
  final String ar, en, howAr, howEn;
  const Ex(this.level, this.ar, this.en, this.howAr, this.howEn);
}

class Section {
  final String id, ar, en;
  final List<Ex> items;
  const Section(this.id, this.ar, this.en, this.items);
}

const sections = [
  Section('knee', 'خشونة الركبة', 'Knee arthritis', [
    Ex(1, 'شد عضلة الفخذ الأمامية', 'Quad sets', 'اضغط الركبة لتحت 5 ثواني', 'Press the knee down for 5 s'),
    Ex(1, 'ثني الركبة بالتدريج', 'Heel slides', 'اسحب كعبك ناحيتك ببطء', 'Slide your heel toward you'),
    Ex(1, 'رفع الرجل وهي مفرودة', 'Straight leg raise', 'ارفع الرجل المفرودة ببطء', 'Raise the straight leg slowly'),
    Ex(2, 'القيام من الكرسي', 'Sit to stand', 'قوم واقعد ببطء', 'Stand and sit slowly'),
    Ex(3, 'الجلوس على الحائط الجزئي', 'Partial wall sit', 'ضهرك على الحيطة وانزل نزلة بسيطة', 'Back on wall, bend slightly'),
  ]),
  Section('hip', 'خشونة الفخذ', 'Hip arthritis', [
    Ex(1, 'الكوبري', 'Bridge', 'ارفع الحوض ببطء', 'Lift hips slowly'),
    Ex(1, 'فتح الركبة وانت نايم', 'Bent knee fall out', 'ركبك متنية وافتح واحدة للجنب', 'Knees bent, open one outward'),
    Ex(2, 'رفع الرجل للجنب', 'Side leg raise', 'نام على جنبك وارفع الرجل اللي فوق', 'On your side, lift top leg'),
    Ex(3, 'مد الرجل للخلف وانت واقف', 'Standing hip extension', 'اسند وارجع برجلك لورا', 'Hold support, move leg back'),
  ]),
  Section('neck', 'الرقبة', 'Neck', [
    Ex(1, 'سحب الذقن للخلف', 'Chin tucks', 'ارجع بذقنك لورا 3 ثواني', 'Draw chin back for 3 s'),
    Ex(1, 'ضم لوحي الكتف', 'Shoulder blade squeeze', 'ضم كتافك لورا 5 ثواني', 'Squeeze shoulders back 5 s'),
    Ex(2, 'مقاومة الرقبة باليد', 'Neck isometrics', 'اضغط راسك على إيدك من غير حركة', 'Press head into hand, no movement'),
    Ex(3, 'إطالة جانب الرقبة', 'Side neck stretch', 'ميل راسك بهدوء 15 ثانية', 'Tilt head gently for 15 s'),
  ]),
  Section('back', 'أسفل الظهر', 'Lower back', [
    Ex(1, 'إمالة الحوض', 'Pelvic tilt', 'الزق ضهرك في الأرض', 'Flatten back to the floor'),
    Ex(1, 'ضم الركبة للصدر', 'Knee to chest', 'اسحب ركبة لصدرك 15 ثانية', 'Hug one knee for 15 s'),
    Ex(2, 'الكوبري', 'Bridge', 'ارفع الحوض ببطء', 'Lift hips slowly'),
    Ex(3, 'مد الذراع والرجل العكسية', 'Bird dog', 'مد ذراع والرجل العكسية', 'Extend opposite arm and leg'),
  ]),
  Section('shoulder', 'الكتف', 'Shoulder', [
    Ex(1, 'مرجحة الذراع', 'Pendulum', 'ميل واسند وحرك دراعك دواير صغيرة', 'Lean on a table, small arm circles'),
    Ex(1, 'تسلق الحائط بالأصابع', 'Wall finger walk', 'اطلع بصوابعك على الحيطة', 'Walk fingers up the wall'),
    Ex(2, 'ضم لوحي الكتف', 'Shoulder blade squeeze', 'ضم كتافك لورا', 'Squeeze shoulders back'),
    Ex(3, 'الضغط على الحائط', 'Wall push-up', 'اتني كوعك وقرب ثم ادفع', 'Bend elbows, then push'),
  ]),
  Section('ankle', 'الكاحل والقدم', 'Ankle and foot', [
    Ex(1, 'تحريك الكاحل', 'Ankle pumps', 'حرك القدم لفوق وتحت', 'Move foot up and down'),
    Ex(1, 'لم الفوطة بالأصابع', 'Towel scrunch', 'لم فوطة بصوابع رجلك', 'Gather a towel with your toes'),
    Ex(2, 'إطالة السمانة', 'Calf stretch', 'اسند على الحيطة ورجل لورا 20 ثانية', 'Hands on wall, leg back, 20 s'),
    Ex(3, 'رفع الكعبين', 'Heel raises', 'اسند وارفع كعبيك', 'Hold support, raise heels'),
  ]),
  Section('hand', 'الكوع واليد', 'Elbow and hand', [
    Ex(1, 'فرد وقفل الأصابع', 'Finger open and close', 'اقفل إيدك وافردها', 'Make a fist, then open'),
    Ex(1, 'ثني وفرد الرسغ', 'Wrist bends', 'حرك الرسغ لفوق وتحت', 'Move wrist up and down'),
    Ex(2, 'عصر كرة طرية', 'Soft ball squeeze', 'اعصر 5 ثواني', 'Squeeze for 5 s'),
    Ex(3, 'لف الساعد', 'Forearm rotation', 'لف كف إيدك لفوق ولتحت', 'Turn palm up and down'),
  ]),
  Section('bone', 'التوازن وصحة العظام', 'Balance and bone health', [
    Ex(1, 'المشي في المكان', 'Marching', 'امشي وانت ساند لو محتاج', 'March, hold support if needed'),
    Ex(2, 'الوقوف على رجل واحدة', 'Single leg stand', 'اسند على كرسي 15 ثانية', 'Hold a chair, 15 s'),
    Ex(3, 'المشي على خط', 'Heel to toe walk', 'جنب الحيطة، كعب قدام صوابع', 'Beside a wall, heel to toe'),
  ]),
  Section('weight', 'التخسيس', 'Weight loss', [
    Ex(1, 'المشي في المكان', 'Marching', '3 دقائق', '3 minutes'),
    Ex(1, 'خطوة للجنب', 'Side steps', 'يمين وشمال', 'Step side to side'),
    Ex(2, 'الضغط على الحائط', 'Wall push-up', 'اتني كوعك ثم ادفع', 'Bend elbows, then push'),
    Ex(2, 'القيام من الكرسي', 'Sit to stand', 'قوم واقعد', 'Stand and sit'),
    Ex(3, 'رفع الكعبين', 'Heel raises', 'ارفع وانزل ببطء', 'Raise and lower slowly'),
  ]),
];

String get warning => tr(
    'التمارين للتوعية ولا تغني عن الكشف. بعد كسر أو عملية لازم تعليمات طبيبك. وقف لو الألم زاد. راجع الطبيب حالًا مع تنميل أو ضعف، فقدان تحكم في البول أو البراز، سخونية، تورم شديد، ألم بعد وقوع، ألم صدر أو نهجان.',
    'For awareness only, not a substitute for a medical visit. After a fracture or surgery, follow your doctor. Stop if pain increases. Seek care at once for numbness or weakness, loss of bladder or bowel control, fever, severe swelling, pain after a fall, chest pain or breathlessness.');

int get level => prefs.getInt('level') ?? 1;
List<Ex> itemsOf(Section s) => s.items.where((e) => e.level <= level).toList();
String get dose => [tr('8 مرات × 1', '8 reps × 1'), tr('10 مرات × 2', '10 reps × 2'), tr('12 مرة × 3', '12 reps × 3')][level - 1];

Future<void> schedule() async {
  final now = DateTime.now();
  var t = DateTime(now.year, now.month, now.day, prefs.getInt('h') ?? 18, prefs.getInt('m') ?? 0);
  if (t.isBefore(now)) t = DateTime(t.year, t.month, t.day + 1, t.hour, t.minute);
  await notes.zonedSchedule(1, tr('وقت التمرين', 'Exercise time'), tr('دقايق لمفاصلك', 'A few minutes for your joints'),
      tz.TZDateTime.from(t, tz.UTC),
      const NotificationDetails(android: AndroidNotificationDetails('daily', 'Daily reminder')),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time);
}

// صوت تنبيه متولد داخل الكود
Uint8List beepBytes() {
  const rate = 8000, n = 1600;
  final d = ByteData(44 + n * 2);
  void text(int o, String x) {
    for (var i = 0; i < x.length; i++) d.setUint8(o + i, x.codeUnitAt(i));
  }
  text(0, 'RIFF'); d.setUint32(4, 36 + n * 2, Endian.little); text(8, 'WAVEfmt ');
  d.setUint32(16, 16, Endian.little); d.setUint16(20, 1, Endian.little); d.setUint16(22, 1, Endian.little);
  d.setUint32(24, rate, Endian.little); d.setUint32(28, rate * 2, Endian.little);
  d.setUint16(32, 2, Endian.little); d.setUint16(34, 16, Endian.little);
  text(36, 'data'); d.setUint32(40, n * 2, Endian.little);
  for (var i = 0; i < n; i++) {
    d.setInt16(44 + i * 2, (sin(2 * pi * 880 * i / rate) * 12000).round(), Endian.little);
  }
  return d.buffer.asUint8List();
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
      valueListenable: lang,
      builder: (_, v, __) => MaterialApp(
            key: ValueKey(v),
            debugShowCheckedModeBanner: false,
            locale: Locale(v == 'en' ? 'en' : 'ar'),
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: ThemeData(colorSchemeSeed: const Color(0xFF00897B)),
            darkTheme: ThemeData(colorSchemeSeed: const Color(0xFF00897B), brightness: Brightness.dark),
            home: v.isEmpty ? const Pick() : const Home(),
          ));
}

class Pick extends StatelessWidget {
  const Pick({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
      body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('اختر اللغة\nChoose language', textAlign: TextAlign.center, style: TextStyle(fontSize: 24)),
        const SizedBox(height: 20),
        FilledButton(onPressed: () => setLang('ar'), child: const Text('العربية')),
        FilledButton(onPressed: () => setLang('en'), child: const Text('English')),
      ])));
}

String today() => DateTime.now().toIso8601String().substring(0, 10);
int daysDone(Section s) => (prefs.getStringList('d_${s.id}') ?? []).length;

int streak() {
  final all = (prefs.getStringList('all') ?? []).toSet();
  var d = DateTime.now();
  String key() => d.toIso8601String().substring(0, 10);
  if (!all.contains(key())) d = DateTime(d.year, d.month, d.day - 1, 12);
  var n = 0;
  while (all.contains(key())) {
    n++;
    d = DateTime(d.year, d.month, d.day - 1, 12);
  }
  return n;
}

Future<void> addOnce(String k) async {
  final l = prefs.getStringList(k) ?? [];
  if (!l.contains(today())) await prefs.setStringList(k, [...l, today()]);
}

const reviewer = ''; // اكتب اسم المراجع الطبي هنا
const rewardId = 'ca-app-pub-3940256099942544/5224354917'; // تجريبي
bool get blocked => prefs.getBool('blocked') ?? false;

const tips = [
  ['غيّر وضعية قعدتك كل 30 دقيقة.', 'Change your sitting position every 30 minutes.'],
  ['ارفع الحاجة بثني الركبة وهي قريبة من جسمك.', 'Lift with bent knees, load close to you.'],
  ['خلي شاشة الموبايل قريبة من مستوى عينك.', 'Hold your phone near eye level.'],
  ['المشي الخفيف مفيد لمعظم حالات الخشونة.', 'Gentle walking helps most arthritis.'],
  ['البس حذاء مريح وثابت.', 'Wear comfortable, stable shoes.'],
];

const extra = Section('extra', 'روتين الصباح', 'Morning routine', [
  Ex(1, 'تحريك الكاحل', 'Ankle pumps', 'حرك القدم لفوق وتحت', 'Move foot up and down'),
  Ex(1, 'ثني الركبة بالتدريج', 'Heel slides', 'اسحب كعبك ببطء', 'Slide your heel slowly'),
  Ex(1, 'إمالة الحوض', 'Pelvic tilt', 'الزق ضهرك في الأرض', 'Flatten back to the floor'),
  Ex(1, 'ضم لوحي الكتف', 'Shoulder blade squeeze', 'ضم كتافك لورا', 'Squeeze shoulders back'),
]);

class Intake extends StatefulWidget {
  const Intake({super.key});
  @override
  State<Intake> createState() => _IntakeState();
}

class _IntakeState extends State<Intake> {
  bool red = false, surgery = false;
  double pain = 3;
  String area = 'knee';

  Future<void> done() async {
    final stop = red || surgery || pain >= 7;
    await prefs.setBool('blocked', stop);
    await prefs.setString('area', area);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('أسئلة قبل ما تبدأ', 'Before you start'))),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Text(tr('فين المشكلة الأساسية؟', 'Where is the main problem?')),
          DropdownButton<String>(
              isExpanded: true,
              value: area,
              items: [for (final x in sections) DropdownMenuItem(value: x.id, child: Text(tr(x.ar, x.en)))],
              onChanged: (v) => setState(() => area = v!)),
          Text('${tr('شدة الألم', 'Pain level')}: ${pain.round()}/10'),
          Slider(value: pain, max: 10, divisions: 10, onChanged: (v) => setState(() => pain = v)),
          SwitchListTile(value: surgery, onChanged: (v) => setState(() => surgery = v),
              title: Text(tr('كسر أو عملية أو وقوع قريب', 'Recent fracture, surgery or fall'))),
          SwitchListTile(value: red, onChanged: (v) => setState(() => red = v),
              title: Text(tr('تنميل أو ضعف، مشكلة تحكم في البول أو البراز، سخونية، تورم شديد، ألم صدر أو نهجان',
                  'Numbness or weakness, bladder or bowel problems, fever, severe swelling, chest pain or breathlessness'))),
          FilledButton(onPressed: done, child: Text(tr('متابعة', 'Continue'))),
        ]),
      );
}

class About extends StatelessWidget {
  const About({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('عن التطبيق والخصوصية', 'About and privacy'))),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          if (reviewer.isNotEmpty) Text('${tr('المراجعة الطبية', 'Medical review')}: $reviewer'),
          Text(tr(
              'إجاباتك وسجل الألم محفوظين على موبايلك، ومش بنرفعهم لسيرفر. التقرير بيتشارك لما انت تختار. إعلانات Google AdMob ممكن تجمع معرّف الإعلانات وبيانات الجهاز والاستخدام حسب سياسة Google. تقرير PDF بيحمّل خط من Google Fonts. حذف التطبيق أو مسح بياناته يمسح السجل، إلا لو النسخ الاحتياطي في أندرويد مفعّل.',
              'Your answers and pain log are stored on your phone and are not uploaded to our server. The report is shared only when you choose. Google AdMob may collect the advertising ID, device and usage data under Google policy. The PDF report downloads a font from Google Fonts. Deleting the app or its data removes the log, unless Android backup is on.')),
          const SizedBox(height: 12),
          Text(warning),
          TextButton(
              onPressed: () => ConsentForm.showPrivacyOptionsForm((_) {}),
              child: Text(tr('إعدادات خصوصية الإعلانات', 'Ad privacy settings'))),
        ]),
      );
}

Future<void> report() async {
  final font = await PdfGoogleFonts.cairoRegular();
  final log = prefs.getStringList('pain2') ?? [];
  String name(String id) {
    for (final x in [...sections, extra]) {
      if (x.id == id) return tr(x.ar, x.en);
    }
    return id;
  }
  final doc = pw.Document();
  doc.addPage(pw.MultiPage(
      theme: pw.ThemeData.withFont(base: font),
      textDirection: lang.value == 'en' ? pw.TextDirection.ltr : pw.TextDirection.rtl,
      build: (_) => [
            pw.Text(tr('تقرير التمارين والألم', 'Exercise and pain report'), style: const pw.TextStyle(fontSize: 20)),
            for (final r in log.map((e) => e.split('|')))
              pw.Text('${r[0]}  ${name(r[1])}: ${r[2]}/10'),
          ]));
  await Printing.sharePdf(bytes: await doc.save(), filename: 'report.pdf');
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  RewardedAd? reward;

  @override
  void initState() {
    super.initState();
    adsReady.addListener(loadReward);
    loadReward();
    if (prefs.getString('area') == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => open(const Intake()));
    }
  }

  Future<void> open(Widget w) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => w));
    if (mounted) setState(() {});
  }

  void loadReward() {
    if (!adsReady.value) return;
    RewardedAd.load(
      adUnitId: rewardId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (a) {
            if (mounted) {
              reward = a;
            } else {
              a.dispose();
            }
          },
          onAdFailedToLoad: (_) {}));
  }

  void openExtra() {
    if (prefs.getString('unlock') == today()) {
      open(const Exercises(extra));
      return;
    }
    final ad = reward;
    if (ad == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('الإعلان لسه بيحمّل، جرّب تاني', 'Ad is loading, try again'))));
      loadReward();
      return;
    }
    reward = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (a) {
          a.dispose();
          loadReward();
        },
        onAdFailedToShowFullScreenContent: (a, _) => a.dispose());
    ad.show(onUserEarnedReward: (_, __) async {
      await prefs.setString('unlock', today());
    });
  }

  @override
  void dispose() {
    adsReady.removeListener(loadReward);
    reward?.dispose();
    super.dispose();
  }

  Future<void> remind(bool on) async {
    if (on) {
      final ok = await notes
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      if (ok != true || !mounted) return;
      final t = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 18, minute: 0));
      if (t == null) return;
      await prefs.setInt('h', t.hour);
      await prefs.setInt('m', t.minute);
      await schedule();
    } else {
      await notes.cancel(1);
    }
    await prefs.setBool('remind', on);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final log = prefs.getStringList('pain2') ?? [];
    final last = log.skip(max(0, log.length - 14));
    return Scaffold(
      appBar: AppBar(title: Text(tr('اتحرك براحة', 'Move Easy')), actions: [
        TextButton(onPressed: () => setLang(tr('en', 'ar')), child: Text(tr('English', 'العربية'))),
      ]),
      body: ListView(padding: const EdgeInsets.all(12), children: [
        Text('🔥 ${tr('أيام متتالية', 'Day streak')}: ${streak()}', style: Theme.of(context).textTheme.headlineSmall),
        SegmentedButton<int>(
            segments: [
              ButtonSegment(value: 1, label: Text(tr('مبتدئ', 'Beginner'))),
              ButtonSegment(value: 2, label: Text(tr('متوسط', 'Medium'))),
              ButtonSegment(value: 3, label: Text(tr('متقدم', 'Advanced'))),
            ],
            selected: {level},
            onSelectionChanged: (v) async {
              await prefs.setInt('level', v.first);
              setState(() {});
            }),
        SwitchListTile(title: Text(tr('تذكير يومي', 'Daily reminder')), value: prefs.getBool('remind') ?? false, onChanged: remind),
        Card(child: ListTile(title: Text('💡 ${tr(tips[DateTime.now().day % tips.length][0], tips[DateTime.now().day % tips.length][1])}'))),
        if (blocked)
          Text(tr('حسب إجاباتك: راجع الطبيب قبل أي تمارين.', 'From your answers: see a doctor before exercising.'),
              style: TextStyle(color: c.error, fontWeight: FontWeight.bold)),
        TextButton(onPressed: () => open(const Intake()), child: Text(tr('إعادة الاستبيان', 'Retake questions'))),
        ListTile(title: Text(tr('روتين الصباح (شاهد إعلان)', 'Morning routine (watch an ad)')), trailing: const Icon(Icons.play_circle), onTap: openExtra),
        TextButton(onPressed: () => report(), child: Text(tr('شارك تقرير PDF', 'Share PDF report'))),
        TextButton(onPressed: () => open(const About()), child: Text(tr('عن التطبيق والخصوصية', 'About and privacy'))),
        for (final s in sections)
          Card(
            color: c.primaryContainer,
            child: ListTile(
              minVerticalPadding: 16,
              title: Text(tr(s.ar, s.en), style: Theme.of(context).textTheme.titleLarge),
              subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${prefs.getString('area') == s.id ? '⭐ ' : ''}${itemsOf(s).length} ${tr('تمارين', 'exercises')} • ${daysDone(s)}/30'),
                LinearProgressIndicator(value: min(daysDone(s) / 30, 1)),
              ]),
              onTap: () async {
                await Navigator.push(context, MaterialPageRoute(builder: (_) => Exercises(s)));
                setState(() {});
              },
            ),
          ),
        if (log.isNotEmpty) ...[
          Text(tr('الألم في آخر 14 تمرين (من 10)', 'Pain, last 14 sessions (out of 10)')),
          SizedBox(
              height: 120,
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                for (final p in last)
                  Expanded(
                      child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                    Text(p.split('|').last),
                    Container(height: int.parse(p.split('|').last) * 9.0 + 2, margin: const EdgeInsets.symmetric(horizontal: 2), color: c.primary),
                  ])),
              ])),
        ],
        const SizedBox(height: 12),
        Text(warning),
      ]),
      bottomNavigationBar: const Banner320(),
    );
  }
}

class Exercises extends StatelessWidget {
  final Section s;
  const Exercises(this.s, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr(s.ar, s.en))),
        body: ListView(padding: const EdgeInsets.all(12), children: [
          for (final e in itemsOf(s)) ListTile(title: Text(tr(e.ar, e.en)), subtitle: Text(dose)),
          FilledButton(
              onPressed: blocked ? null : () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Player(s))),
              child: Text(blocked ? tr('راجع الطبيب الأول', 'See a doctor first') : tr('ابدأ التمرين', 'Start workout'))),
        ]),
        bottomNavigationBar: const Banner320(),
      );
}
class Player extends StatefulWidget {
  final Section s;
  const Player(this.s, {super.key});
  @override
  State<Player> createState() => _PlayerState();
}

class _PlayerState extends State<Player> {
  int i = 0, rest = 0;
  final sound = AudioPlayer();
  double pain = 0;
  Timer? timer;
  InterstitialAd? inter;

  @override
  void initState() {
    super.initState();
    if (adsReady.value) InterstitialAd.load(
        adUnitId: interId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
            onAdLoaded: (a) => mounted ? inter = a : a.dispose(),
            onAdFailedToLoad: (_) {}));
  }

  @override
  void dispose() {
    timer?.cancel();
    sound.dispose();
    inter?.dispose();
    super.dispose();
  }

  void next() {
    timer?.cancel();
    setState(() {
      i++;
      rest = i < itemsOf(widget.s).length ? 20 : 0;
    });
    if (rest > 0) {
      timer = Timer.periodic(const Duration(seconds: 1), (t) {
        setState(() => rest--);
        if (rest <= 3) sound.play(BytesSource(beepBytes()));
        if (rest <= 0) t.cancel();
      });
    }
  }

  Future<void> finish() async {
    await addOnce('all');
    await addOnce('d_${widget.s.id}');
    final log = prefs.getStringList('pain2') ?? [];
    await prefs.setStringList('pain2', [...log, '${today()}|${widget.s.id}|${pain.round()}']);
    final ad = inter;
    inter = null;
    if (ad != null) {
      ad.fullScreenContentCallback = FullScreenContentCallback(
          onAdDismissedFullScreenContent: (a) => a.dispose(),
          onAdFailedToShowFullScreenContent: (a, _) => a.dispose());
      await ad.show();
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final items = itemsOf(widget.s);
    final big = Theme.of(context).textTheme.headlineMedium;
    final List<Widget> body;
    if (i >= items.length) {
      body = [
        Text(tr('برافو، خلصت', 'Well done'), style: big),
        Text('${tr('الألم دلوقتي', 'Pain now')}: ${pain.round()}/10'),
        Slider(value: pain, max: 10, divisions: 10, onChanged: (v) => setState(() => pain = v)),
        if (pain >= 7) Text(tr('الألم عالي. وقف التمارين وراجع الطبيب.', 'Pain is high. Stop and see a doctor.')),
        FilledButton(onPressed: finish, child: Text(tr('حفظ', 'Save'))),
      ];
    } else if (rest > 0) {
      body = [
        Text('${tr('راحة', 'Rest')} $rest', style: big),
        Text('${tr('التالي', 'Next')}: ${tr(items[i].ar, items[i].en)}'),
        TextButton(onPressed: () => setState(() { timer?.cancel(); rest = 0; }),
            child: Text(tr('تخطي الراحة', 'Skip rest'))),
      ];
    } else {
      final e = items[i];
      body = [
        picture(e),
        Text(tr(e.ar, e.en), style: big, textAlign: TextAlign.center),
        Text(tr(e.howAr, e.howEn), textAlign: TextAlign.center),
        Text(dose, style: big),
        FilledButton(onPressed: next, child: Text(tr('تم، اللي بعده', 'Done, next'))),
      ];
    }
    return Scaffold(
      appBar: AppBar(title: Text(tr(widget.s.ar, widget.s.en))),
      body: Center(
          child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(children: body))),
    );
  }
}

// رسوم متحركة لكل تمرين. لو حطيت GIF في assets/ex/ هيظهر بدلها.
Widget picture(Ex e) => Image.asset('assets/ex/${e.ar}.gif',
    height: 240, errorBuilder: (_, __, ___) => poses.containsKey(e.ar)
        ? Figure(e.ar, key: ValueKey(e.ar))
        : const Icon(Icons.self_improvement, size: 150));

class Figure extends StatefulWidget {
  final String name;
  const Figure(this.name, {super.key});
  @override
  State<Figure> createState() => _FigureState();
}

class _FigureState extends State<Figure> with SingleTickerProviderStateMixin {
  late final AnimationController c =
      AnimationController(vsync: this, duration: const Duration(seconds: 2))
        ..repeat(reverse: true);
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
      size: const Size.square(240),
      painter: FigurePainter(widget.name, c, Theme.of(context).colorScheme));
}

class FigurePainter extends CustomPainter {
  final String name;
  final Animation<double> t;
  final ColorScheme colors;
  FigurePainter(this.name, this.t, this.colors) : super(repaint: t);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    final pair = poses[name]!
        .map((s) => s.split(' ').map(double.parse).toList())
        .toList();
    Offset p(int i) => Offset.lerp(Offset(pair[0][i * 2], pair[0][i * 2 + 1]),
        Offset(pair[1][i * 2], pair[1][i * 2 + 1]), t.value)!;
    final body = Paint()
      ..color = colors.primary
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    final prop = Paint()
      ..color = colors.outline
      ..strokeWidth = 1.5;
    void line(Offset a, Offset b, [Paint? k]) => canvas.drawLine(a, b, k ?? body);
    line(const Offset(0, 92), const Offset(100, 92), prop);
    if (name == 'القيام من الكرسي') {
      line(const Offset(26, 68), const Offset(46, 68), prop);
      line(const Offset(28, 40), const Offset(28, 92), prop);
      line(const Offset(44, 68), const Offset(44, 92), prop);
    }
    if (name == 'رفع الكعبين') {
      line(const Offset(72, 52), const Offset(72, 92), prop);
      line(const Offset(72, 52), const Offset(88, 52), prop);
      line(const Offset(88, 52), const Offset(88, 92), prop);
    }
    if (name == 'الضغط على الحائط' || name == 'تسلق الحائط بالأصابع' || name == 'إطالة السمانة') {
      line(const Offset(87, 5), const Offset(87, 92), prop);
    }
    // 0 الرأس، 1 الكتف، 2 الحوض، ثم الذراعين والرجلين
    line(p(0), p(1));
    line(p(1), p(2));
    for (final a in [3, 5]) {
      line(p(1), p(a));
      line(p(a), p(a + 1));
    }
    for (final l in [7, 9]) {
      line(p(2), p(l));
      line(p(l), p(l + 1));
    }
    canvas.drawCircle(p(0), 6, body);
  }

  @override
  bool shouldRepaint(FigurePainter old) => old.name != name;
}

const poses = {
  'الجلوس على الحائط الجزئي': ['50 18 50 32 50 58 52 46 54 60 52 46 54 60 50 74 52 90 50 74 52 90', '50 26 50 40 48 65 56 52 62 62 56 52 62 62 64 72 62 90 64 72 62 90'],
  'رفع الرجل للجنب': ['15 74 25 80 55 82 32 88 20 86 38 74 52 80 70 84 90 86 70 86 90 88', '15 74 25 80 55 82 32 88 20 86 38 74 52 80 70 70 88 58 70 86 90 88'],
  'مد الرجل للخلف وانت واقف': ['50 18 50 32 50 58 62 44 74 50 62 44 74 50 50 74 52 90 50 74 52 90', '50 18 50 32 50 58 62 44 74 50 62 44 74 50 50 74 52 90 38 72 26 84'],
  'مقاومة الرقبة باليد': ['50 18 50 32 50 58 62 40 58 24 52 46 54 60 50 74 52 90 50 74 52 90', '52 18 50 32 50 58 63 40 60 24 52 46 54 60 50 74 52 90 50 74 52 90'],
  'إطالة جانب الرقبة': ['50 18 50 32 50 58 52 46 54 60 52 46 54 60 50 74 52 90 50 74 52 90', '59 20 50 32 50 58 52 46 54 60 52 46 54 60 50 74 52 90 50 74 52 90'],
  'مرجحة الذراع': ['66 36 58 46 42 60 56 60 52 74 70 54 80 58 44 75 40 90 50 75 52 90', '66 36 58 46 42 60 62 60 68 72 70 54 80 58 44 75 40 90 50 75 52 90'],
  'تسلق الحائط بالأصابع': ['50 18 50 32 50 58 64 44 84 42 52 46 54 60 50 74 52 90 50 74 52 90', '50 18 50 32 50 58 68 26 84 10 52 46 54 60 50 74 52 90 50 74 52 90'],
  'إطالة السمانة': ['56 22 54 36 48 60 70 42 85 36 70 42 85 36 62 73 60 90 38 75 28 90', '62 24 60 38 54 62 74 46 85 36 74 46 85 36 68 74 60 90 40 76 28 90'],
  'الوقوف على رجل واحدة': ['50 18 50 32 50 58 62 42 72 50 62 42 72 50 50 74 52 90 50 74 52 90', '50 18 50 32 50 58 62 42 72 50 62 42 72 50 50 74 52 90 64 64 54 76'],
  'المشي على خط': ['50 18 50 32 50 58 52 46 54 60 52 46 54 60 56 73 62 90 46 74 40 90', '50 18 50 32 50 58 52 46 54 60 52 46 54 60 46 74 40 90 56 73 62 90'],
  'شد عضلة الفخذ الأمامية': ['30 42 30 53 32 85 24 68 22 86 24 68 22 86 56 79 80 85 56 80 80 86', '30 42 30 53 32 85 24 68 22 86 24 68 22 86 56 85 80 85 56 80 80 86'],
  'رفع الرجل وهي مفرودة': ['15 82 25 85 55 85 40 88 52 88 40 88 52 88 70 85 88 85 68 68 75 87', '15 82 25 85 55 85 40 88 52 88 40 88 52 88 69 74 83 64 68 68 75 87'],
  'ثني الركبة بالتدريج': ['15 82 25 85 55 85 40 88 52 88 40 88 52 88 72 86 90 86 72 86 90 86', '15 82 25 85 55 85 40 88 52 88 40 88 52 88 68 65 68 87 72 86 90 86'],
  'القيام من الكرسي': ['38 30 40 42 38 65 50 52 62 50 50 52 62 50 60 65 60 90 60 65 60 90', '58 14 58 26 58 55 68 34 78 32 68 34 78 32 60 72 60 90 60 72 60 90'],
  'سحب الذقن للخلف': ['58 19 50 32 50 58 52 46 54 60 52 46 54 60 50 74 52 90 50 74 52 90', '49 18 50 32 50 58 52 46 54 60 52 46 54 60 50 74 52 90 50 74 52 90'],
  'ضم لوحي الكتف': ['50 17 50 30 50 56 32 42 24 30 68 42 76 30 43 73 40 90 57 73 60 90', '50 17 50 30 50 56 32 48 20 38 68 48 80 38 43 73 40 90 57 73 60 90'],
  'إمالة الحوض': ['15 82 25 85 55 80 40 88 52 88 40 88 52 88 68 66 72 87 68 66 72 87', '15 82 25 85 55 87 40 88 52 88 40 88 52 88 68 66 72 87 68 66 72 87'],
  'ضم الركبة للصدر': ['15 82 25 85 55 85 40 88 52 88 40 88 52 88 68 66 72 87 68 66 72 87', '15 82 25 85 55 85 34 74 46 66 40 88 52 88 46 64 60 66 68 66 72 87'],
  'الكوبري': ['15 82 25 85 55 85 40 88 52 88 40 88 52 88 68 66 72 87 68 66 72 87', '15 82 25 85 53 68 40 88 52 88 40 88 52 88 70 64 72 87 70 64 72 87'],
  'مد الذراع والرجل العكسية': ['22 48 32 55 62 55 32 71 32 87 32 71 32 87 62 87 80 87 62 87 80 87', '20 50 32 55 62 55 18 54 4 53 32 71 32 87 78 55 94 54 62 87 80 87'],
  'المشي في المكان': ['50 18 50 32 50 58 60 44 68 36 42 46 36 58 66 62 60 78 50 74 52 90', '50 18 50 32 50 58 42 46 36 58 60 44 68 36 50 74 52 90 66 62 60 78'],
  'الضغط على الحائط': ['50 24 52 36 42 60 66 42 84 36 66 42 84 36 35 75 28 90 35 75 28 90', '66 28 66 40 50 62 66 54 84 40 66 54 84 40 39 76 28 90 39 76 28 90'],
  'رفع الكعبين': ['50 18 50 32 50 58 60 44 70 52 60 44 70 52 50 74 52 90 50 74 52 90', '50 11 50 25 50 51 60 38 70 50 60 38 70 50 50 68 52 84 50 68 52 84'],
  'خطوة للجنب': ['50 17 50 30 50 56 42 44 40 58 58 44 60 58 43 73 40 90 57 73 60 90', '50 17 50 30 50 56 32 34 20 30 68 34 80 30 38 73 32 90 68 72 78 90'],
};

class Banner320 extends StatefulWidget {
  const Banner320({super.key});
  @override
  State<Banner320> createState() => _BannerState();
}

class _BannerState extends State<Banner320> {
  BannerAd? ad;
  bool loaded = false;

  @override
  void initState() {
    super.initState();
    adsReady.addListener(load);
    load();
  }

  void load() {
    if (!adsReady.value || ad != null) return;
    ad = BannerAd(
      adUnitId: bannerId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => loaded = true);
        },
        onAdFailedToLoad: (a, _) => a.dispose(),
      ),
    )..load();
  }

  @override
  void dispose() {
    adsReady.removeListener(load);
    ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => loaded
      ? SafeArea(child: SizedBox(height: 50, child: AdWidget(ad: ad!)))
      : const SizedBox.shrink();
}
