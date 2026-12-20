import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:sharif_rush/game/run.dart';

void main() {
  late Run r;
  setUp(() {
    r = Run(18)..nextRow = double.infinity;
  });
  void wait(int frames) {
    for (int i = 0; i < frames; i++) {
      r.tick(.05);
    }
  }

  void touch(Kind k) {
    r.drops.add(Drop(1, k, 0));
    r.tick(.01);
  }

  test('start, rapid swipes, limits', () {
    expect([r.lives, r.score, r.coins], [3, 0, 0]);
    for (final direction in [1.0, -1.0]) {
      for (int i = 0; i < 8; i++) {
        r.swipe(direction, 0);
      }
      wait(9);
      expect(r.x, 1 + direction);
    }
  });
  test('immunity permits prizes, then expires and game ends', () {
    touch(Kind.bin);
    touch(Kind.gate);
    expect(r.lives, 2);
    for (final k in Kind.values.where((k) => k.value > 0)) {
      touch(k);
    }
    expect(r.coins, 130);
    expect(r.drops, isEmpty);
    wait(31);
    touch(Kind.bin);
    expect(r.lives, 1);
    wait(31);
    touch(Kind.bin);
    expect(r.over, isTrue);
    final s = r.score;
    wait(50);
    expect(r.score, s);
  });
  test('safe adjacent path for 10000 rows', () {
    final patterns = Patterns(Random(9));
    for (int i = 0; i < 10000; i++) {
      final previous = patterns.safe;
      final items = patterns.next(i.toDouble());
      expect((previous - patterns.safe).abs(), lessThanOrEqualTo(1));
      expect(
        items.where((d) => d.kind.obstacle && d.lane == patterns.safe),
        isEmpty,
      );
      expect(items.map((e) => e.lane).toSet().length, items.length);
    }
  });
  test('freeze, ramp, cap', () {
    r.paused = true;
    wait(50);
    expect(r.time, 0);
    r.paused = false;
    wait(50);
    expect(r.speed, inExclusiveRange(10, 20));
    wait(1400);
    expect(r.speed, 20);
  });
  test('jump, slide, shield, magnet and multiplier', () {
    r.swipe(0, -1);
    wait(5);
    touch(Kind.crate);
    wait(12);
    r.swipe(0, 1);
    touch(Kind.gate);
    touch(Kind.shield);
    touch(Kind.bin);
    expect(r.shield, isFalse);
    expect(r.lives, 3);
    touch(Kind.magnet);
    touch(Kind.boost);
    r.drops.add(Drop(0, Kind.book, 0));
    r.tick(.01);
    expect(r.coins, 10);
    expect(r.bonus, 20);
    wait(205);
    expect(r.magnet + r.boost, 0);
  });

  test(
    'a player reacting after 300 ms can follow the clear lane at top speed',
    () {
      final game = Run(921)..time = 100;
      double last = 0;
      for (int i = 0; i < 60 * 180; i++) {
        final next = game.drops.where(
          (d) => !d.kind.obstacle && d.distance > 0,
        );
        if (next.isNotEmpty && game.time - last > .3) {
          final lane = next.first.lane;
          if (lane != game.target)
            game.swipe((lane - game.target).toDouble(), 0);
        }
        final before = game.drops.where((d) => !d.kind.obstacle).toList();
        game.tick(1 / 60);
        if (before.any((d) => !game.drops.contains(d))) last = game.time;
      }
      expect(game.lives, 3);
      expect(game.meters, closeTo(3600, .01));
    },
  );
}
