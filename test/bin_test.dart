import 'package:flutter_test/flutter_test.dart';
import 'package:sharif_rush/game/jump.dart';
import 'package:sharif_rush/game/run.dart';

void main() {
  for (final speed in [10, 20]) {
    for (final fps in [30, 60, 120]) {
      test('bin at $speed m/s and $fps fps clears at visible height', () {
        final r = Run(3)
          ..time = speed == 10 ? 0 : 100
          ..nextRow = double.infinity
          ..shield = true;
        final bin = Drop(1, Kind.bin, speed * .30);
        r.drops.add(bin);
        r.swipe(0, -1);
        while (bin.distance > 0) {
          r.tick(1 / fps);
        }
        expect(bin.cleared, true);
        for (int i = 0; i < 2 * fps; i++) {
          r.tick(1 / fps);
        }
        expect(r.drops, isEmpty);
        expect(r.lives, 3);
        expect(r.immune, 0);
        expect(r.shield, true);
      });
    }
  }
  test(
    'short jump and running into bin cost one life each outside immunity',
    () {
      for (final left in [0.0, .07, .69]) {
        final r = Run()
          ..nextRow = double.infinity
          ..jump = left;
        r.drops.add(Drop(1, Kind.bin, 0));
        r.tick(.01);
        expect(r.lives, 2);
        expect(r.immune, greaterThan(0));
        expect(r.drops, isEmpty);
      }
    },
  );
  test(
    'rim height matches the player arc, with time to rise during approach',
    () {
      final r = Run()
        ..nextRow = double.infinity
        ..jump = .54;
      final bin = Drop(1, Kind.bin, .84);
      r.drops.add(bin);
      expect(Leap.clearsBin(r.jump), false);
      r.tick(.1);
      expect(Leap.clearsBin(r.jump), true);
      expect(bin.cleared, true);
      expect(r.lives, 3);
    },
  );
}
