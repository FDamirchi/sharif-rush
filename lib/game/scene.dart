import '../audio/rush_sound.dart';
import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'vista.dart';
import 'run.dart';

class RushGame extends FlameGame {
  RushGame(this.runner, this.chaser, this.onCoins, this.onEnd, {int? seed})
    : run = Run(seed) {
    pauseWhenBackgrounded = false;
  }
  final int runner, chaser;
  final void Function(int) onCoins;
  final VoidCallback onEnd;
  final Run run;
  final countdown = ValueNotifier<int>(3);
  double _readyLeft = 3;
  final hud = ValueNotifier<int>(0);
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    addAll([
      Campus(this),
      Traffic(this),
      Actor(this, false),
      Actor(this, true),
    ]);
  }

  @override
  void update(double dt) {
    if (run.paused || run.over) return;
    // Let Flame mount the scenery while all gameplay clocks stay still.
    if (_readyLeft > 0) {
      super.update(0);
      _readyLeft = max(0.0, _readyLeft - dt);
      countdown.value = _readyLeft.ceil();
      if (_readyLeft == 0) RushSound.state('run');
      return;
    }
    final before = run.coins;
    final old = run.score;
    final lives = run.lives;
    final shield = run.shield;
    final rewards = run.missions.earned;
    final previousMagnet = run.magnet;
    final previousBoost = run.boost;
    final previousFlash = run.flash;
    run.tick(dt);
    if (!run.over) {
      if (run.lives < lives) {
        RushSound.effect('hit');
      } else if (run.missions.earned > rewards) {
        RushSound.effect('goal');
      } else if (run.shield != shield ||
          run.magnet > previousMagnet ||
          run.boost > previousBoost ||
          (run.flash > previousFlash && run.lastValue == 0)) {
        RushSound.effect('power');
      } else if (run.coins > before) {
        RushSound.effect('coin');
      }
    }
    super.update(dt);
    if (before != run.coins) onCoins(run.coins - before);
    if (old != run.score ||
        lives != run.lives ||
        shield != run.shield ||
        run.over)
      hud.value++;
    if (run.over) {
      pauseEngine();
      onEnd();
    }
  }

  void freeze() {
    run.paused = true;
    pauseEngine();
  }

  void resumeRun() {
    _readyLeft = 3;
    countdown.value = 3;
    run.paused = false;
    resumeEngine();
  }
}

abstract class Layer extends Component {
  Layer(this.g);
  final RushGame g;
  Run get r => g.run;
  double get w => g.size.x;
  double get h => g.size.y;
  double get unit => min(w / 390, h / 720);
  double y(double depth) => h * (.335 + .425 * depth);
  double spacing(double depth) => w * (.096 + .158 * depth);
  double center(double lane, double depth) =>
      w / 2 + (lane - 1) * spacing(depth);
  double depth(double distance) => 1 - distance / Run.horizon;
}

class Campus extends Layer {
  Campus(super.g);
  @override
  void render(Canvas c) {
    Art(c).campus(w, h, r.meters);
  }
}

class Traffic extends Layer {
  Traffic(super.g);
  @override
  void render(Canvas c) {
    final a = Art(c);
    for (final d in r.drops.reversed) {
      final z = depth(d.distance);
      final bob = d.kind.obstacle ? 0.0 : sin(5 * r.time + d.lane) * 3 * unit;
      a.at(
        center(d.lane.toDouble(), z),
        y(z) + bob,
        unit * (.55 + .58 * z),
        () => a.item(d.kind),
      );
    }
  }
}

class Actor extends Layer {
  Actor(super.g, this.player);
  final bool player;
  @override
  void render(Canvas c) {
    final a = Art(c);
    final x = center(r.x, 1);
    final feet = player ? y(1) : h * (.94 - .04 * r.immune / 1.5);
    a.at(x, feet, unit, () {
      a.rect(-23, -4, 46, 9, 0x55122339, 5);
      if (player) {
        if (r.hit > 0)
          a.rect(-w / unit, -h / unit, w * 2 / unit, h * 2 / unit, 0x25ff3636);
        if (r.flash > 0) {
          final rise = (.55 - r.flash) * 100;
          a.label(
            r.lastValue > 0 ? '+${r.lastValue}' : 'POWER',
            0,
            -98 - rise,
            23,
            gold,
          );
          for (int i = 0; i < 8; i++) {
            a.dot(
              cos(i * pi / 4) * (27 + rise),
              -38 + sin(i * pi / 4) * (27 + rise),
              3,
              gold,
            );
          }
        }
        if (r.immune > 0 && (r.time * 13).floor().isEven) return;
        c.translate(0, -88 * r.lift);
        if (r.shield) {
          a.dot(0, -40, 48, 0x5539ffcd);
          c.drawCircle(
            const Offset(0, -40),
            48,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3
              ..color = const Color(mint),
          );
        }
      }
      a.person(
        player ? g.runner : g.chaser,
        r.time,
        sliding: player && r.slide > 0,
        jumping: player && r.jump > 0,
      );
    });
  }
}
