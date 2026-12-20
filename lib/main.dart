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
  Widget stats() => Row(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: [stat('رکورد', p.best), stat('سکه', p.coins)],
  );
  Widget menu() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Text(
        'SHARIF',
        style: TextStyle(
          fontSize: 34,
          letterSpacing: 6,
          height: 1,
          color: Color(mint),
        ),
      ),
      Transform.rotate(
        angle: -.055,
        child: const Text(
          'RUSH',
          style: TextStyle(
            fontSize: 65,
            height: 1.15,
            fontStyle: FontStyle.italic,
            color: Color(gold),
            shadows: [Shadow(color: Color(0xffcd5538), offset: Offset(0, 5))],
          ),
        ),
      ),
      const SizedBox(height: 14),
      AspectRatio(
        aspectRatio: 2,
        child: CustomPaint(painter: RushBanner(p.runner, p.chaser)),
      ),
      stats(),
      button('شروع بازی', start, main: true),
      button('فروشگاه و شخصیت‌ها', () => change(PageMode.shop)),
      button('آمار من', () => change(PageMode.stats)),
      button('تنظیمات', () => change(PageMode.settings)),
      const SizedBox(height: 16),
      const Text(
        'برای تغییر مسیر به چپ یا راست بکش\nبالا برای پرش  •  پایین برای سر خوردن',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 13, color: Color(0xffc2d4eb)),
      ),
    ],
  );
  Widget shop() => Column(
    children: [
      title('انتخاب شخصیت'),
      Text(
        'موجودی  ${p.coins} سکه',
        style: const TextStyle(color: Color(gold)),
      ),
      for (int id = 0; id < 6; id++) ...[
        if (id % 3 == 0)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              id == 0 ? 'دونده' : 'تعقیب‌کننده',
              style: const TextStyle(color: Color(mint)),
            ),
          ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CustomPaint(
            size: const Size(38, 52),
            painter: Portraits([id]),
          ),
          title: Text(Profile.names[id]),
          trailing: FilledButton(
            onPressed:
                id == p.runner ||
                    id == p.chaser ||
                    (!p.owned.contains(id) && p.coins < Profile.prices[id])
                ? null
                : () {
                    setState(() => p.choose(id));
                    persist();
                  },
            child: Text(
              id == p.runner || id == p.chaser
                  ? 'فعال'
                  : p.owned.contains(id)
                  ? 'انتخاب'
                  : '${Profile.prices[id]} سکه',
            ),
          ),
        ),
      ],
      button('منوی اصلی', back),
    ],
  );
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

  Widget hud(RushGame g) => SafeArea(
    child: Align(
      alignment: Alignment.topCenter,
      child: ValueListenableBuilder<int>(
        valueListenable: g.hud,
        builder: (context, _, child) {
          final r = g.run;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: const Color(ink),
                  borderRadius: BorderRadius.circular(19),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      onPressed: pause,
                      tooltip: 'توقف',
                      icon: const Icon(Icons.pause_rounded),
                    ),
                    Row(
                      children: [
                        for (int i = 0; i < 3; i++)
                          Icon(
                            Icons.favorite,
                            size: 18,
                            color: Color(i < r.lives ? red : 0xff506080),
                          ),
                      ],
                    ),
                    Text('${r.score} امتیاز'),
                    Text(
                      '${r.coins} سکه',
                      style: const TextStyle(color: Color(gold)),
                    ),
                  ],
                ),
              ),
              if (p.showGoals) MissionStrip(r.missions, r.time),
              if (r.combo >= 2 || r.shield || r.boost > 0 || r.magnet > 0)
                ColoredBox(
                  color: const Color(ink),
                  child: Text(
                    [
                      if (r.combo >= 2) ' زنجیره ${r.combo} ',
                      if (r.shield) ' سپر ',
                      if (r.magnet > 0) ' آهنربا ${r.magnet.ceil()} ',
                      if (r.boost > 0) ' دوبرابر ${r.boost.ceil()} ',
                    ].join(' • '),
                    style: const TextStyle(color: Color(mint), fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          );
        },
      ),
    ),
  );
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
              hud(g),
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
                      child: panel(),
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

class Portraits extends CustomPainter {
  Portraits(this.ids);
  final List<int> ids;
  @override
  void paint(Canvas canvas, Size size) {
    final a = Art(canvas);
    for (final e in ids.indexed) {
      a.at(
        size.width * (e.$1 + 1) / (ids.length + 1),
        size.height * .92,
        size.height / 94,
        () {
          a.rect(-26, -3, 52, 9, 0x77000000, 6);
          a.person(e.$2, .07);
        },
      );
    }
  }

  @override
  bool shouldRepaint(Portraits oldDelegate) => true;
}
