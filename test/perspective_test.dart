import 'package:flutter_test/flutter_test.dart';
import 'package:sharif_rush/game/perspective.dart';
import 'package:sharif_rush/game/run.dart';

void main() {
  test(
    'painted stripes and items keep the same ground position at all speeds',
    () {
      expect(Road.depth(Run.horizon), 0);
      expect(Road.depth(0), 1);
      expect(Road.height(Road.depth(Run.behindCamera)), greaterThan(1));
      for (final speed in [10, 20]) {
        for (int frame = 0; frame < 120; frame++) {
          final meters = speed * frame / 60;
          final row = Road.rows(meters, 3.8).firstWhere((e) => e.$1 == 9);
          expect(row.$2, closeTo(Road.depth(34.2 - meters), 1e-10));
        }
      }
      expect(
        Road.depth(0) - Road.depth(2),
        greaterThan(Road.depth(40) - Road.depth(42)),
      );
    },
  );
  test('visual arc has constant acceleration and ends on the ground', () {
    final y = [
      for (int i = 0; i <= 8; i++) Leap.height(Run.jumpDuration * (8 - i) / 8),
    ];
    expect([y.first, y[4], y.last], [0, 1, 0]);
    for (int i = 1; i < 8; i++) {
      expect(y[i - 1] - 2 * y[i] + y[i + 1], closeTo(-.125, 1e-9));
    }
  });
  test(
    'cleared crate cannot collide again on landing and exits the screen',
    () {
      final run = Run(5)
        ..nextRow = double.infinity
        ..jump = .09;
      final crate = Drop(1, Kind.crate, .86);
      run.drops.add(crate);
      for (int i = 0; i < 20; i++) {
        run.tick(.01);
      }
      expect(run.jump, 0);
      expect(run.lives, 3);
      expect(crate.cleared, true);
      expect(run.drops, contains(crate));
      for (int i = 0; i < 120; i++) {
        run.tick(.01);
      }
      expect(run.drops, isEmpty);
    },
  );
  test(
    'missed lane stays visible until below the screen without giving points',
    () {
      final run = Run(8)..nextRow = double.infinity;
      run.drops.add(Drop(0, Kind.book, 1));
      for (int i = 0; i < 5; i++) {
        run.tick(.1);
      }
      expect(run.drops.single.distance, lessThan(-2));
      run.swipe(-1, 0);
      for (int i = 0; i < 10; i++) {
        run.tick(.1);
      }
      expect(run.drops, isEmpty);
      expect(run.coins, 0);
    },
  );
}
