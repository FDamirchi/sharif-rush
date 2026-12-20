import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sharif_rush/data/profile.dart';
import 'package:sharif_rush/shop.dart';
import 'package:sharif_rush/game/vista.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('outfits require funds, persist and never charge twice', () async {
    String? saved;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(Profile.channel, (call) async {
      if (call.method == 'read') return saved;
      saved = call.arguments;
      return true;
    });
    final p = Profile()..coins = 100;
    expect(p.wear(3), isFalse);
    expect(p.wear(-1), isFalse);
    expect(p.wear(1), isTrue);
    await p.save();
    final q = await Profile.load();
    expect(q.outfit, 1);
    q.wear(0);
    q.wear(1);
    expect(q.coins, 10);
  });
  testWidgets('preview is free and the explicit purchase equips the outfit', (
    t,
  ) async {
    final p = Profile()..coins = 200;
    var saves = 0;
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: CampusShop(p, () => saves++)),
        ),
      ),
    );
    await t.tap(find.text('لباس'));
    await t.pump();
    await t.ensureVisible(find.text('غروب'));
    await t.pump();
    await t.tap(find.text('غروب'));
    await t.pump();
    expect(p.coins, 200);
    expect(p.outfit, 0);
    final banner = find.byWidgetPredicate(
      (w) => w is CustomPaint && w.painter is RushBanner,
    );
    expect((t.widget<CustomPaint>(banner).painter as RushBanner).outfit, 2);
    final buy = find.textContaining('خرید و انتخاب');
    await t.ensureVisible(buy);
    await t.pump();
    await t.tap(buy);
    await t.pump();
    expect([p.coins, p.outfit, saves], [40, 2, 1]);
  });
}
