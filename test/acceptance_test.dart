import 'package:flame/game.dart' show GameWidget;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sharif_rush/data/profile.dart';
import 'package:sharif_rush/game/run.dart';
import 'package:sharif_rush/game/scene.dart';
import 'package:sharif_rush/main.dart';

void main() {
  test('each priced item is removed and credited exactly once', () {
    const prices = {
      Kind.notes: 5,
      Kind.book: 10,
      Kind.coffee: 15,
      Kind.phone: 20,
      Kind.laptop: 30,
      Kind.card: 50,
    };
    for (final entry in prices.entries) {
      final run = Run(2)..nextRow = double.infinity;
      run.drops.add(Drop(1, entry.key, 0));
      run.tick(.01);
      run.tick(.01);
      expect(run.drops, isEmpty);
      expect(run.coins, entry.value);
      expect(run.score, entry.value);
    }
  });

  testWidgets('a full round stops on the last hit and saves only once', (
    t,
  ) async {
    t.view.physicalSize = const Size(360, 740);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    String? disk;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(Profile.channel, (call) async {
      if (call.method == 'read') return disk;
      disk = call.arguments as String;
      return true;
    });
    final p = Profile()..coins = 100;
    await t.pumpWidget(RushApp(p, seed: 8));
    await t.tap(find.text('شروع بازی'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    RushGame current() =>
        t.widget<GameWidget<RushGame>>(find.byType(GameWidget<RushGame>)).game!;
    final g = current();
    final r = g.run;
    for (int i = 0; i < 650 && !r.over; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await t.pumpAndSettle();
    expect(r.lives, 0);
    expect(g.paused, isTrue);
    expect(r.coins, greaterThan(0));
    expect(find.text('گرفتنت!'), findsOneWidget);
    expect(find.text('${r.score}'), findsWidgets);
    expect(find.text('${r.coins}'), findsWidgets);
    final endTime = r.time;
    await t.pump(const Duration(seconds: 4));
    expect(r.time, endTime);
    final saved = await Profile.load();
    expect(saved.coins, 100 + r.coins);
    expect(saved.best, r.score);
    expect(saved.rounds, 1);
    await t.ensureVisible(find.text('شروع مجدد'));
    await t.tap(find.text('شروع مجدد'));
    await t.pump();
    final fresh = current().run;
    expect([fresh.score, fresh.coins, fresh.lives, fresh.target], [0, 0, 3, 1]);
    expect(p.coins, saved.coins);
    expect(p.rounds, 1);
  });
}
