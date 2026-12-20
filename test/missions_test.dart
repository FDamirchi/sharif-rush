import 'package:flutter_test/flutter_test.dart';
import 'package:sharif_rush/game/missions.dart';
import 'package:sharif_rush/game/run.dart';

void main() {
  test('one payment for each goal, including simultaneous goals', () {
    final m = Missions();
    for (var i = 0; i < 8; i++) {
      m.collect();
    }
    expect(m.advance(200, 20), 90);
    expect(m.advance(225, 21), 0);
    expect(m.earned, 90);
    expect(m.completed, 3);
    expect(m.next, isNull);
    expect(m.notice(21), 90);
    expect(m.notice(22), 0);
  });
  test('damage resets unfinished clean distance only', () {
    final m = Missions();
    m.advance(68, 6);
    m.loseLife(69);
    expect(m.advance(70, 7), 0);
    expect(m.clean.value, 1);
    expect(m.advance(139, 13), 20);
    m.loseLife(140);
    expect(m.advance(210, 20), 40);
    expect(m.earned, 60);
  });
  test('pause, single credit, score independence and restart', () {
    final r = Run(5)..nextRow = double.infinity;
    for (var i = 0; i < 80; i++) {
      r.tick(.1);
    }
    expect(r.coins, 20);
    expect(r.score, r.meters.floor());
    r.paused = true;
    final before = r.missions.distance.value;
    r.tick(.1);
    expect(r.missions.distance.value, before);
    expect(Run().missions.earned, 0);
  });
  test('power-ups do not count as priced items', () {
    final r = Run(3)..nextRow = double.infinity;
    for (final kind in [
      Kind.shield,
      Kind.magnet,
      Kind.boost,
      ...List.filled(8, Kind.notes),
    ]) {
      r.drops.add(Drop(1, kind, 0));
      r.tick(.01);
    }
    expect(r.missions.items.complete, isTrue);
    expect(r.coins, 70);
    expect(r.bonus, 80);
    expect(r.missions.earned, 30);
  });
}
