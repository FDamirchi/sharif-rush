import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sharif_rush/main.dart';
import 'package:sharif_rush/data/profile.dart';
import 'package:sharif_rush/game/mission_widgets.dart';
import 'package:sharif_rush/game/run_hud.dart';
import 'package:sharif_rush/game/scene.dart';

void main() {
  testWidgets('small phone: settings, stats, shop and hidden goals', (t) async {
    t.view.physicalSize = const Size(320, 568);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(Profile.channel, (call) async => true);
    final p = Profile();
    await t.pumpWidget(RushApp(p));
    Future<void> tap(String label) async {
      final f = find.text(label);
      await t.ensureVisible(f);
      await t.pump();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await tap('تنظیمات');
    await tap('نوار مأموریت هنگام بازی');
    await tap('لرزش تصویر هنگام ضربه');
    expect(p.shake || p.showGoals, isFalse);
    await tap('منوی اصلی');
    await tap('آمار من');
    await tap('پنج رکورد برتر');
    await tap('منوی اصلی');
    await tap('فروشگاه');
    await tap('لباس');
    await tap('شب نئونی');
    expect(find.textContaining('کم داری'), findsOneWidget);
    await tap('منوی اصلی');
    await t.tap(find.text('شروع بازی'));
    await t.pump();
    expect(find.byType(MissionStrip), findsNothing);
    expect(t.widget<RunHud>(find.byType(RunHud)).game.shake, isFalse);
  });
  testWidgets('all powers and large values fit on a narrow phone', (t) async {
    final game = RushGame(0, 3, (_) {}, () {});
    game.run
      ..coins = 999999
      ..meters = 1234567
      ..shield = true
      ..boost = 9
      ..magnet = 6
      ..combo = 124;
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 280,
            child: RunHud(game, onPause: () {}, showGoals: true),
          ),
        ),
      ),
    );
    expect(find.text('999999'), findsOneWidget);
    expect(find.text('سپر'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
