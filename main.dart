import 'dart:async';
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

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  prefs = await SharedPreferences.getInstance();
  await notes.initialize(const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher')));
  MobileAds.instance.initialize();
  runApp(const App());
}

class Ex {
  final String name, how, dose;
  const Ex(this.name, this.how, this.dose);
}

class Section {
  final String title;
  final IconData icon;
  final List<Ex> items;
  const Section(this.title, this.icon, this.items);
}

const sections = [
  Section('خشونة الركبة', Icons.directions_walk, [
    Ex('شد عضلة الفخذ الأمامية', 'افرد رجلك وانت قاعد أو نايم، واضغط الركبة لتحت 5 ثواني.', '10 مرات × 2'),
    Ex('رفع الرجل وهي مفرودة', 'نام على ضهرك، اتني رجل وارفع التانية مفرودة لمستوى الركبة المتنية.', '8 مرات لكل رجل'),
    Ex('ثني الركبة بالتدريج', 'نام على ضهرك واسحب كعبك ناحيتك ببطء ثم ارجع.', '10 مرات لكل رجل'),
    Ex('القيام من الكرسي', 'من كرسي ثابت قوم واقعد ببطء، واسند لو محتاج.', '8 مرات × 2'),
  ]),
  Section('الرقبة', Icons.accessibility_new, [
    Ex('سحب الذقن للخلف', 'ارجع بذقنك لورا من غير ما تميل راسك، واثبت 3 ثواني.', '10 مرات'),
    Ex('ضم لوحي الكتف', 'ضم كتافك لورا ولتحت واثبت 5 ثواني.', '10 مرات'),
  ]),
  Section('أسفل الظهر', Icons.airline_seat_flat, [
    Ex('إمالة الحوض', 'نام على ضهرك وركبك متنية، والزق ضهرك في الأرض 5 ثواني.', '10 مرات'),
    Ex('ضم الركبة للصدر', 'اسحب ركبة واحدة لصدرك بهدوء 15 ثانية.', '3 مرات لكل رجل'),
    Ex('الكوبري', 'ارفع الحوض ببطء لحد ما الجسم يبقى خط مستقيم.', '8 مرات × 2'),
    Ex('مد الذراع والرجل العكسية', 'على إيديك وركبك، مد ذراع والرجل العكسية 5 ثواني.', '6 مرات لكل جنب'),
  ]),
  Section('التخسيس (خفيف على المفاصل)', Icons.favorite, [
    Ex('المشي في المكان', 'امشي بسرعة تقدر تتكلم معاها.', '5 دقائق'),
    Ex('الضغط على الحائط', 'إيديك على الحيطة، اتني كوعك وقرب ثم ادفع.', '10 مرات × 2'),
    Ex('رفع الكعبين', 'اسند على كرسي وارفع كعبيك ثم انزل ببطء.', '12 مرة × 2'),
    Ex('خطوة للجنب', 'خطوة يمين وشمال مع تحريك الذراعين.', '3 دقائق'),
  ]),
];

const warning =
    'التمارين للتوعية ولا تغني عن الكشف. وقف فورًا لو الألم زاد. '
    'راجع الطبيب حالًا لو عندك تنميل أو ضعف في الأطراف، فقدان تحكم في البول أو البراز، '
    'سخونية، تورم شديد، ألم بعد وقوع، أو ألم صدر أو نهجان.';

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'اتحرك براحة',
        debugShowCheckedModeBanner: false,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: ThemeData(colorSchemeSeed: const Color(0xFF0F6E6A)),
        home: const Home(),
      );
}

String today() => DateTime.now().toIso8601String().substring(0, 10);
int daysDone(Section s) => (prefs.getStringList('d_${s.title}') ?? []).length;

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

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  Future<void> toggle(bool on) async {
    if (on) {
      final ok = await notes
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      if (ok != true) return;
      await notes.periodicallyShow(1, 'وقت التمرين', 'دقايق بسيطة لمفاصلك النهارده',
          RepeatInterval.daily,
          const NotificationDetails(android: AndroidNotificationDetails('daily', 'تذكير يومي')),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle);
    } else {
      await notes.cancel(1);
    }
    await prefs.setBool('remind', on);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final pain = prefs.getStringList('pain') ?? [];
    return Scaffold(
      appBar: AppBar(title: const Text('اتحرك براحة')),
      body: ListView(padding: const EdgeInsets.all(12), children: [
        Text('أيام متتالية: ${streak()}', style: Theme.of(context).textTheme.headlineSmall),
        SwitchListTile(
            title: const Text('تذكير يومي'),
            value: prefs.getBool('remind') ?? false,
            onChanged: toggle),
        for (final s in sections)
          Card(
            color: c.primaryContainer,
            child: InkWell(
              onTap: () async {
                await Navigator.push(context, MaterialPageRoute(builder: (_) => Exercises(s)));
                setState(() {});
              },
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(s.icon, size: 36),
                  Text(s.title, style: Theme.of(context).textTheme.titleLarge),
                  Text('خطة 30 يوم: خلصت ${daysDone(s)}'),
                  LinearProgressIndicator(value: (daysDone(s) / 30).clamp(0.0, 1.0)),
                ]),
              ),
            ),
          ),
        if (pain.isNotEmpty) const Text('سجل الألم (من 10)'),
        for (final p in pain.reversed.take(14)) Text(p),
        const SizedBox(height: 12),
        const Text(warning),
      ]),
      bottomNavigationBar: const Banner320(),
    );
  }
}

// رسوم متحركة لكل تمرين. لو حطيت GIF في assets/ex/ هيظهر بدلها.
Widget picture(Ex e) => Image.asset('assets/ex/${e.name}.gif',
    height: 240, errorBuilder: (_, __, ___) => Figure(e.name, key: ValueKey(e.name)));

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
    if (name == 'الضغط على الحائط') {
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

class Exercises extends StatelessWidget {
  final Section s;
  const Exercises(this.s, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(s.title)),
        body: ListView(padding: const EdgeInsets.all(12), children: [
          for (final e in s.items)
            ListTile(title: Text(e.name), subtitle: Text(e.dose)),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => Navigator.pushReplacement(
                context, MaterialPageRoute(builder: (_) => Player(s))),
            child: const Text('ابدأ التمرين'),
          ),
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
  double pain = 0;
  Timer? timer;
  InterstitialAd? inter;

  @override
  void initState() {
    super.initState();
    InterstitialAd.load(
        adUnitId: interId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
            onAdLoaded: (a) => mounted ? inter = a : a.dispose(),
            onAdFailedToLoad: (_) {}));
  }

  @override
  void dispose() {
    timer?.cancel();
    inter?.dispose();
    super.dispose();
  }

  void next() {
    timer?.cancel();
    setState(() {
      i++;
      rest = i < widget.s.items.length ? 20 : 0;
    });
    if (rest > 0) {
      timer = Timer.periodic(const Duration(seconds: 1), (t) {
        setState(() => rest--);
        if (rest <= 0) t.cancel();
      });
    }
  }

  Future<void> finish() async {
    await addOnce('all');
    await addOnce('d_${widget.s.title}');
    final log = prefs.getStringList('pain') ?? [];
    await prefs.setStringList('pain', [...log, '${today()}  ${widget.s.title}: ${pain.round()}']);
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
    final items = widget.s.items;
    final big = Theme.of(context).textTheme.headlineMedium;
    final List<Widget> body;
    if (i >= items.length) {
      body = [
        Text('برافو، خلصت', style: big),
        Text('الألم دلوقتي: ${pain.round()} من 10'),
        Slider(value: pain, max: 10, divisions: 10, onChanged: (v) => setState(() => pain = v)),
        if (pain >= 7) const Text('الألم عالي. وقف التمارين وراجع الطبيب.'),
        FilledButton(onPressed: finish, child: const Text('حفظ')),
      ];
    } else if (rest > 0) {
      body = [
        Text('راحة $rest', style: big),
        Text('التالي: ${items[i].name}'),
        TextButton(onPressed: () => setState(() { timer?.cancel(); rest = 0; }),
            child: const Text('تخطي الراحة')),
      ];
    } else {
      final e = items[i];
      body = [
        picture(e),
        Text(e.name, style: big, textAlign: TextAlign.center),
        Text(e.how, textAlign: TextAlign.center),
        Text(e.dose, style: big),
        FilledButton(onPressed: next, child: const Text('تم، اللي بعده')),
      ];
    }
    return Scaffold(
      appBar: AppBar(title: Text(widget.s.title)),
      body: Center(
          child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(children: body))),
    );
  }
}

class Banner320 extends StatefulWidget {
  const Banner320({super.key});
  @override
  State<Banner320> createState() => _BannerState();
}

class _BannerState extends State<Banner320> {
  late final BannerAd ad;
  bool loaded = false;

  @override
  void initState() {
    super.initState();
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
    ad.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => loaded
      ? SafeArea(child: SizedBox(height: 50, child: AdWidget(ad: ad)))
      : const SizedBox.shrink();
}
