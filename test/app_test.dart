import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sharif_rush/data/profile.dart';
import 'package:sharif_rush/main.dart';
import 'package:sharif_rush/game/scene.dart';
import 'package:flame/game.dart' show GameWidget;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  String? saved;
  setUp(() {
    saved = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(Profile.channel, (call) async {
          if (call.method == 'read') return saved;
          saved = call.arguments;
          return true;
        });
  });
  test('shop, balance, rank and selections survive reload', () async {
    final p = Profile();
    expect(p.choose(1), isFalse);
    p.coins = 350;
    p.choose(1);
    p.choose(1);
    p.choose(4);
    p.finish(345);
    p.finish(8);
    await p.save();
    final q = await Profile.load();
    expect([q.runner, q.chaser, q.coins, q.best], [1, 4, 20, 345]);
    expect(q.choose(1), isTrue);
    expect(q.coins, 20);
  });
  testWidgets('background stays paused, back, restart and menu', (t) async {
    await t.pumpWidget(RushApp(Profile(), seed: 2));
    Future<void> tap(String s) async {
      await t.ensureVisible(find.text(s));
      await t.tap(find.text(s));
      await t.pump();
      await t.pump(const Duration(milliseconds: 80));
    }

    await tap('شروع بازی');
    RushGame current() =>
        t.widget<GameWidget>(find.byType(GameWidget<RushGame>)).game
            as RushGame;
    final g = current();
    expect(g.countdown.value, 3);
    await t.dragFrom(const Offset(300, 300), const Offset(100, 0));
    await t.pump(const Duration(milliseconds: 1100));
    expect(g.countdown.value, 2);
    expect(g.run.target, 1);
    expect(g.run.time, 0);
    await t.pump(const Duration(seconds: 1));
    expect(g.countdown.value, 1);
    await t.pump(const Duration(seconds: 1));
    expect(g.countdown.value, 0);
    await t.dragFrom(const Offset(300, 300), const Offset(100, 0));
    await t.pump();
    expect(g.run.target, 2);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pump();
    expect(g.paused, isTrue);
    final stoppedAt = g.run.time;
    await tap('ادامه');
    expect(g.countdown.value, 3);
    expect(g.run.time, stoppedAt);
    expect(g.paused, isFalse);
    await t.binding.handlePopRoute();
    await t.pump();
    expect(g.paused, isTrue);
    await tap('شروع مجدد');
    expect(current().run.lives, 3);
    expect(current(), isNot(g));
    await t.binding.handlePopRoute();
    await t.pump();
    await tap('منوی اصلی');
    expect(find.text('شروع بازی'), findsOneWidget);
  });
}
