import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sharif_rush/data/profile.dart';
import 'package:sharif_rush/main.dart';
import 'package:sharif_rush/game/scene.dart';
import 'package:flame/game.dart' show GameWidget;

void main() {
  testWidgets('capture a seeded round', (t) async {
    t.view.physicalSize = const Size(390, 800);
    t.view.devicePixelRatio = 1;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(Profile.channel, (call) async => true);
    for (final entry in {
      'Campus': 'assets/NotoSans-Bold.ttf',
      'Farsi': 'assets/NotoSansArabic-Bold.ttf',
      'MaterialIcons': 'fonts/MaterialIcons-Regular.otf',
    }.entries) {
      final loader = FontLoader(entry.key)
        ..addFont(rootBundle.load(entry.value));
      await loader.load();
    }
    final key = GlobalKey();
    final dir = Directory('build/frames')..createSync();
    await t.pumpWidget(
      RepaintBoundary(key: key, child: RushApp(Profile(), seed: 8)),
    );
    int frame = 0;
    Future<void> record(int count) async {
      for (int i = 0; i < count; i++) {
        await t.pump(const Duration(milliseconds: 50));
        await t.runAsync(() async {
          final image =
              await (key.currentContext!.findRenderObject()
                      as RenderRepaintBoundary)
                  .toImage(pixelRatio: 1.4);
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          File(
            '${dir.path}/${frame++}.png',
          ).writeAsBytesSync(data!.buffer.asUint8List());
          image.dispose();
        });
      }
    }

    Future<void> swipe(double dx) async {
      await t.dragFrom(const Offset(190, 530), Offset(dx, 0));
    }

    await record(32);
    await t.tap(find.text('شروع بازی'));
    await record(110);
    final game =
        t.widget<GameWidget>(find.byType(GameWidget<RushGame>)).game
            as RushGame;
    expect(game.run.coins, greaterThan(0));
    while (game.run.bestCombo < 3 && frame < 360) {
      final prizes = game.run.drops.where(
        (d) => !d.kind.obstacle && d.distance > 0,
      );
      if (prizes.isNotEmpty) {
        final lane = prizes.first.lane;
        if (game.run.target != lane)
          await swipe(lane > game.run.target ? 100 : -100);
      }
      await record(4);
    }
    expect(game.run.bestCombo, greaterThanOrEqualTo(3));
    await record(13);
    await t.tap(find.byTooltip('توقف'));
    await record(26);
    await t.tap(find.text('ادامه'));
    await record(68);
    while (!game.run.over && frame < 1010) {
      final r = game.run;
      final obstacles = r.drops.where((d) => d.kind.obstacle && d.distance > 0);
      if (obstacles.isNotEmpty) {
        final lane = obstacles.first.lane;
        if (r.target != lane) await swipe(lane > r.target ? 100 : -100);
      }
      await record(6);
    }
    expect(game.run.over, isTrue);
    await record(42);
  });
}
