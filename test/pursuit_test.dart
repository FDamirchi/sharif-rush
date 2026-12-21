import 'package:flutter_test/flutter_test.dart';
import 'package:sharif_rush/game/pursuit.dart';
import 'package:sharif_rush/game/run.dart';

void main() {
  for (final speed in [10.0, 20.0]) {
    for (final kind in [Kind.crate, Kind.gate]) {
      test(
        'chaser repeats ${kind.name} clearance at the same point at $speed m/s',
        () {
          final r = Run(5)
            ..time = speed == 10 ? 0 : 100
            ..nextRow = double.infinity;
          final trail = Pursuit();
          final obstacle = Drop(1, kind, .31 * speed);
          r.drops.add(obstacle);
          r.swipe(0, kind == Kind.crate ? -1 : 1);
          void advance() {
            trail.record(r);
            r.tick(1 / 60);
            trail.record(r);
          }

          while (obstacle.distance > 0) {
            advance();
          }
          expect(obstacle.cleared, true);
          final remaining = kind == Kind.crate ? r.jump : r.slide;
          final at = r.meters;
          while (r.meters < at + Pursuit.gap) {
            advance();
          }
          expect(r.drops, contains(obstacle));
          expect(
            kind == Kind.crate ? trail.pose.jump : trail.pose.slide,
            closeTo(remaining, .018),
          );
          expect(r.lives, 3);
          expect(r.coins, 0);
          for (int i = 0; i < 90; i++) {
            advance();
          }
          expect(r.drops, isEmpty);
          expect(trail.pose.jump + trail.pose.slide, 0);
        },
      );
    }
  }
  test('chaser follows the same lane and stays still during pause', () {
    final r = Run()..nextRow = double.infinity;
    final p = Pursuit()..record(r);
    r.swipe(1, 0);
    for (int i = 0; i < 5; i++) {
      r.tick(.05);
      p.record(r);
    }
    expect(r.x, 2);
    expect(p.pose.lane, 1);
    for (int i = 0; i < 11; i++) {
      r.tick(.05);
      p.record(r);
    }
    expect(p.pose.lane, 2);
    final before = p.pose;
    r.paused = true;
    for (int i = 0; i < 80; i++) {
      r.tick(.05);
      p.record(r);
    }
    expect(p.pose, before);
  });
  test('standing still under a gate still costs a life', () {
    final r = Run()..nextRow = double.infinity;
    r.drops.add(Drop(1, Kind.gate, 0));
    r.tick(.01);
    expect(r.lives, 2);
  });
}
