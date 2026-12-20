import 'game/run_hud.dart';
import 'shop.dart';
import 'audio/rush_sound.dart';
import 'game/mission_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flame/game.dart' show GameWidget;
import 'data/profile.dart';
import 'game/vista.dart';
import 'game/scene.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(RushApp(await Profile.load()));
}

enum PageMode { home, shop, settings, stats, ranks, run, pause, over }

class RushApp extends StatelessWidget {
  const RushApp(this.profile, {super.key, this.seed});
  final Profile profile;
  final int? seed;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark,
      fontFamily: 'Campus',
      fontFamilyFallback: const ['Farsi'],
      scaffoldBackgroundColor: const Color(ink),
    ),
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: Shell(profile, seed),
    ),
  );
}

class Shell extends StatefulWidget {
  const Shell(this.profile, this.seed, {super.key});
  final Profile profile;
  final int? seed;
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with WidgetsBindingObserver {
  Profile get p => widget.profile;
  PageMode mode = PageMode.home;
  RushGame? game;
  Offset? origin;
  bool saveError = false;
  @override
  void initState() {
    super.initState();
    RushSound.load();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    RushSound.state('home');
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) pause();
  }

  Future<void> persist() async {
    try {
      await p.save();
      if (mounted && saveError) setState(() => saveError = false);
    } catch (_) {
      if (mounted) setState(() => saveError = true);
    }
  }

  void change(PageMode value) => setState(() {
    origin = null;
    mode = value;
    RushSound.state(value == PageMode.run ? 'ready' : value.name);
  });
  void start() {
    game = RushGame(
      p.runner,
      p.chaser,
      (n) {
        p.coins += n;
        persist();
      },
      () {
        final r = game!.run;
        p.finish(
          r.score,
          meters: r.meters.floor(),
          roundCoins: r.coins,
          chain: r.bestCombo,
          completed: r.missions.completed,
        );
        persist();
        change(PageMode.over);
      },
      seed: widget.seed,
      shake: p.shake,
      outfit: p.outfit,
    );
    change(PageMode.run);
  }

  void pause() {
    if (mode != PageMode.run) return;
    game!.freeze();
    change(PageMode.pause);
  }

  void back() {
    if (mode == PageMode.run) {
      pause();
      return;
    }
    if (mode != PageMode.home) {
      game = null;
      change(PageMode.home);
    }
  }

  Widget button(String title, VoidCallback action, {bool main = false}) =>
      Padding(
        padding: const EdgeInsets.only(top: 9),
        child: FilledButton(
          onPressed: action,
          style: FilledButton.styleFrom(
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            backgroundColor: Color(main ? gold : 0xff30476b),
            foregroundColor: Color(main ? ink : white),
          ),
          child: Text(title, style: const TextStyle(fontSize: 17)),
        ),
      );
  Widget title(String value) => Text(
    value,
    textAlign: TextAlign.center,
    style: const TextStyle(fontSize: 26, color: Color(white)),
  );
  Widget stat(String key, int value) => Column(
    children: [
      Text('$value', style: const TextStyle(color: Color(gold), fontSize: 23)),
      Text(key, style: const TextStyle(color: Color(white), fontSize: 13)),
    ],
  );
  Widget menu() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const FittedBox(
        child: Row(
          textDirection: TextDirection.ltr,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'SHARIF ',
              style: TextStyle(
                color: Color(mint),
                fontSize: 32,
                letterSpacing: 1.1,
              ),
            ),
            Text(
              'RUSH',
              style: TextStyle(
                color: Color(gold),
                fontSize: 42,
                fontStyle: FontStyle.italic,
                shadows: [
                  Shadow(color: Color(0xffce5031), offset: Offset(0, 3)),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      AspectRatio(
        aspectRatio: 2,
        child: CustomPaint(
          painter: RushBanner(p.runner, p.chaser, outfit: p.outfit),
        ),
      ),
      const SizedBox(height: 10),
      Row(
        children: [
          for (final entry in [
            (Icons.emoji_events_rounded, 'رکورد', p.best),
            (Icons.monetization_on, 'سکه', p.coins),
          ])
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: const Color(0xff1d3354),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(entry.$1, size: 20, color: const Color(gold)),
                      Text(
                        ' ${entry.$2}  ${entry.$3}',
                        style: const TextStyle(color: Color(white)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      button('شروع بازی', start, main: true),
      const SizedBox(height: 10),
      Row(
        children: [
          for (final entry in [
            (Icons.storefront_rounded, 'فروشگاه', PageMode.shop),
            (Icons.bar_chart_rounded, 'آمار من', PageMode.stats),
            (Icons.settings_rounded, 'تنظیمات', PageMode.settings),
          ])
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Material(
                  color: const Color(0xff294568),
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => change(entry.$3),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 11,
                        horizontal: 3,
                      ),
                      child: Column(
                        children: [
                          Icon(entry.$1, color: const Color(mint)),
                          const SizedBox(height: 4),
                          FittedBox(
                            child: Text(
                              entry.$2,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      const SizedBox(height: 16),
      const Text(
        'چپ و راست برای تغییر مسیر\nبالا برای پرش  •  پایین برای سر خوردن',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 13, color: Color(0xffc2d4eb)),
      ),
    ],
  );
  Widget shop() =>
      Column(children: [CampusShop(p, persist), button('منوی اصلی', back)]);
  Widget panel() {
    final over = mode == PageMode.over;
    return switch (mode) {
      PageMode.home => menu(),
      PageMode.shop => shop(),
      PageMode.settings => Column(
        children: [
          title('تنظیمات'),
          const SizedBox(height: 12),
          const SoundControls(),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('لرزش تصویر هنگام ضربه'),
            value: p.shake,
            onChanged: (value) {
              setState(() => p.shake = value);
              persist();
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('نوار مأموریت هنگام بازی'),
            value: p.showGoals,
            onChanged: (value) {
              setState(() => p.showGoals = value);
              persist();
            },
          ),
          button('منوی اصلی', back),
        ],
      ),
      PageMode.stats => Column(
        children: [
          title('آمار من'),
          const Text(
            'دورهای تمام‌شده از زمان نصب این به‌روزرسانی',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12),
          ),
          for (final row in [
            ('تعداد بازی‌ها', p.rounds),
            ('مسافت کل به متر', p.totalMeters),
            ('سکه‌های کسب‌شده', p.earned),
            ('بلندترین زنجیره', p.longestChain),
            ('مأموریت کامل', p.goals),
          ])
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(row.$1),
              trailing: Text(
                '${row.$2}',
                style: const TextStyle(color: Color(gold), fontSize: 18),
              ),
            ),
          button('پنج رکورد برتر', () => change(PageMode.ranks)),
          button('منوی اصلی', back),
        ],
      ),
      PageMode.ranks => Column(
        children: [
          title('پنج رکورد برتر'),
          if (p.records.isEmpty) const Text('هنوز دوری تمام نشده'),
          for (final e in p.records.indexed)
            ListTile(
              leading: Text('#${e.$1 + 1}'),
              title: Text('${e.$2} امتیاز'),
            ),
          button('منوی اصلی', back),
        ],
      ),
      _ => Column(
        children: [
          title(over ? 'گرفتنت!' : 'بازی متوقف شد'),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              stat('امتیاز', game!.run.score),
              stat('سکهٔ دور', game!.run.coins),
              stat('رکورد', p.best),
            ],
          ),
          MissionSummary(game!.run.missions),
          Text(
            'بهترین زنجیره  ${game!.run.bestCombo}   •   ${game!.run.comboPoints} امتیاز اضافه',
            style: const TextStyle(fontSize: 12, color: Color(gold)),
          ),
          const SoundControls(),
          if (!over)
            button('ادامه', () {
              game!.resumeRun();
              change(PageMode.run);
            }, main: true),
          button('شروع مجدد', start, main: over),
          button('منوی اصلی', back),
        ],
      ),
    };
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: mode == PageMode.home,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) back();
    },
    child: Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (game case final g?) ...[
            GameWidget(key: ObjectKey(g), game: g),
            if (mode == PageMode.run) ...[
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanDown: (d) =>
                    origin = g.countdown.value == 0 ? d.localPosition : null,
                onPanUpdate: (d) {
                  if (origin == null) return;
                  final delta = d.localPosition - origin!;
                  if (delta.distance >= 20) {
                    g.run.swipe(delta.dx, delta.dy);
                    origin = null;
                  }
                },
              ),
              IgnorePointer(
                child: Center(
                  child: ValueListenableBuilder<int>(
                    valueListenable: g.countdown,
                    builder: (_, number, child) => number == 0
                        ? const SizedBox.shrink()
                        : TweenAnimationBuilder<double>(
                            key: ValueKey(number),
                            tween: Tween(begin: .72, end: 1.0),
                            curve: Curves.easeOutBack,
                            duration: const Duration(milliseconds: 260),
                            builder: (_, scale, badge) =>
                                Transform.scale(scale: scale, child: badge),
                            child: Container(
                              width: 106,
                              height: 106,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: const Color(ink),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  width: 5,
                                  color: const Color(mint),
                                ),
                              ),
                              child: Text(
                                '$number',
                                style: const TextStyle(
                                  fontSize: 56,
                                  height: 1,
                                  color: Color(gold),
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
              ),
              RunHud(g, onPause: pause, showGoals: p.showGoals),
            ],
          ] else
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xff157e87),
                    Color(0xff182944),
                    Color(0xff4b346d),
                  ],
                ),
              ),
            ),
          if (mode != PageMode.run)
            ColoredBox(
              color: game == null ? Colors.transparent : Colors.black54,
              child: SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(18),
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 380),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(ink),
                        border: Border.all(
                          color: const Color(0xff466580),
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Material(
                        type: MaterialType.transparency,
                        child: panel(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (saveError)
            const Align(
              alignment: Alignment.bottomCenter,
              child: ColoredBox(
                color: Colors.red,
                child: Text('ذخیره انجام نشد'),
              ),
            ),
        ],
      ),
    ),
  );
}
