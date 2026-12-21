import 'jump.dart';
import 'missions.dart';
import 'dart:math';

enum Kind {
  crate,
  gate,
  bin,
  notes(5),
  book(10),
  coffee(15),
  phone(20),
  laptop(30),
  card(50),
  shield,
  magnet,
  boost;

  const Kind([this.value = 0]);
  final int value;
  bool get obstacle => index < 3;
}

class Drop {
  Drop(this.lane, this.kind, this.distance);
  final int lane;
  final Kind kind;
  double distance;
  bool cleared = false;
}

class Patterns {
  Patterns(this.random);
  final Random random;
  int safe = 1, row = 0;
  List<Drop> next(double distance) {
    final choices = [0, 1, 2]..removeWhere((l) => (l - safe).abs() > 1);
    safe = row == 0 ? 1 : choices[random.nextInt(choices.length)];
    final blocked = [0, 1, 2]
      ..remove(safe)
      ..shuffle(random);
    final count = row > 3 && random.nextBool() ? 2 : 1;
    final prize = row % 5 == 3
        ? Kind.values[9 + random.nextInt(3)]
        : Kind.values[3 + random.nextInt(row == 0 ? 1 : 6)];
    row++;
    return [
      for (final lane in blocked.take(count))
        Drop(lane, Kind.values[random.nextInt(3)], distance),
      Drop(safe, prize, distance),
    ];
  }
}

class Run {
  final missions = Missions();
  Run([int? seed]) : patterns = Patterns(Random(seed));
  final Patterns patterns;
  final drops = <Drop>[];
  static const horizon = 42.0;
  static const behindCamera = -11.0;
  static const jumpDuration = Leap.duration;
  static const slideDuration = .65;
  double time = 0,
      meters = 0,
      x = 1,
      immune = 0,
      jump = 0,
      slide = 0,
      magnet = 0,
      boost = 0;
  double flash = 0, hit = 0, nextRow = 23;
  int target = 1, lives = 3, coins = 0, bonus = 0, lastValue = 0;
  bool shield = false, paused = false;
  bool get over => lives == 0;
  static const comboWindow = 3.2;
  int combo = 0, bestCombo = 0, comboPoints = 0;
  double comboLeft = 0;
  int get score => meters.floor() + bonus + comboPoints;
  int get chainReward => ((combo - 2) * 5).clamp(0, 20).toInt();

  double get speed => min(20.0, 10 + time * .16);
  double get lift => sin(pi * jump / jumpDuration);
  void swipe(double dx, double dy) {
    if (paused || over) return;
    if (dx.abs() > dy.abs()) {
      target = (target + dx.sign.toInt()).clamp(0, 2).toInt();
    } else if (jump == 0 && slide == 0) {
      if (dy < 0) {
        jump = jumpDuration;
      } else if (dy > 0) {
        slide = slideDuration;
      }
    }
  }

  void tick(double dt) {
    if (paused || over || dt <= 0) return;
    // Bound a delayed frame so a system stall cannot skip several rows.
    var left = min(dt, .1);
    while (left > 0 && !over) {
      final step = min(left, 1 / 120);
      _advance(step);
      left -= step;
    }
  }

  void _advance(double dt) {
    time += dt;
    double decay(double t) => max(0.0, t - dt);
    comboLeft = decay(comboLeft);
    if (comboLeft == 0) combo = 0;
    immune = decay(immune);
    jump = decay(jump);
    slide = decay(slide);
    magnet = decay(magnet);
    boost = decay(boost);
    flash = decay(flash);
    hit = decay(hit);
    x += (target - x).clamp(-6 * dt, 6 * dt);
    final move = speed * dt;
    meters += move;
    if (nextRow - meters <= horizon) {
      drops.addAll(patterns.next(nextRow - meters + move));
      nextRow += max(14.0, speed * 1.12);
    }
    for (final d in drops) {
      d.distance -= move;
      if (d.cleared) continue;
      // Judge the tall bin at the player's feet, not 0.85 m before arrival.
      if (d.kind == Kind.bin && d.distance > 0) continue;
      final near = (d.lane - x).abs() < .43;
      final pulled =
          magnet > 0 && d.kind.value > 0 && (d.lane - x).abs() <= 1.1;
      if (d.distance.abs() <= .85 && (near || pulled)) {
        // Cleared obstacles stay visible for the follower without a second hit.
        if ((d.kind == Kind.bin && Leap.clearsBin(jump)) ||
            (d.kind == Kind.crate && lift > .32) ||
            (d.kind == Kind.gate && slide > 0)) {
          d.cleared = true;
          continue;
        }
        _touch(d.kind);
        d.distance = double.negativeInfinity;
        if (over) break;
      }
    }
    drops.removeWhere((d) => d.distance < behindCamera);
    coins += missions.advance(meters, time);
  }

  void _touch(Kind k) {
    if (k.obstacle) {
      if (immune > 0) return;
      if (shield) {
        shield = false;
        immune = .3;
        return;
      }
      lives--;
      combo = 0;
      comboLeft = 0;
      missions.loseLife(meters);
      immune = 1.5;
      hit = .35;
      return;
    }
    flash = .55;
    lastValue = k.value;
    coins += k.value;
    if (k.value > 0) {
      missions.collect();
      combo++;
      bestCombo = max(bestCombo, combo);
      comboLeft = comboWindow;
      comboPoints += chainReward;
    }
    bonus += k.value * (boost > 0 ? 2 : 1);
    if (k == Kind.shield) shield = true;
    if (k == Kind.magnet) magnet = 8;
    if (k == Kind.boost) boost = 10;
  }
}
