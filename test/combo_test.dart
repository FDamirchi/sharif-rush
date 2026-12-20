import 'package:flutter_test/flutter_test.dart';
import 'package:sharif_rush/game/run.dart';

void main() {
  late Run r;
  setUp(() => r = Run(5)..nextRow = double.infinity);
  void take(Kind k) {
    r.drops.add(Drop(1, k, 0));
    r.tick(.01);
  }

  test('combo bonus caps, separate from coins and boost', () {
    take(Kind.boost);
    for (int i = 0; i < 7; i++) {
      take(Kind.book);
    }
    expect(r.coins, 70);
    expect(r.bonus, 140);
    expect(r.comboPoints, 5 + 10 + 15 + 20 + 20);
    expect(r.score, r.meters.floor() + 210);
    expect(r.bestCombo, 7);
  });
  test('shield protects streak, damage breaks it, best survives', () {
    take(Kind.book);
    take(Kind.shield);
    take(Kind.bin);
    expect(r.combo, 1);
    for (int i = 0; i < 5; i++) {
      r.tick(.1);
    }
    take(Kind.notes);
    take(Kind.bin);
    expect(r.combo, 0);
    expect(r.bestCombo, 2);
    expect(Run().bestCombo, 0);
  });
  test('only active gameplay consumes the timer', () {
    take(Kind.book);
    r.paused = true;
    for (int i = 0; i < 40; i++) {
      r.tick(.1);
    }
    expect(r.combo, 1);
    r.paused = false;
    for (int i = 0; i < 33; i++) {
      r.tick(.1);
    }
    expect(r.combo, 0);
  });
}
