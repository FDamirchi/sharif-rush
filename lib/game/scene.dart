import '../audio/rush_sound.dart';
import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'vista.dart';
import 'run.dart';

class RushGame extends FlameGame {
  RushGame(
    this.runner,
    this.chaser,
    this.onCoins,
    this.onEnd, {
    int? seed,
    this.shake = true,
    this.outfit = 0,
  }) : run = Run(seed) {
    pauseWhenBackgrounded = false;
  }
  final int runner, chaser;
  final bool shake;
  final int outfit;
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

  @override
  void renderTree(Canvas canvas) {
    final impact = run.hit / .35;
    if (!shake || impact <= 0 || run.over) {
      super.renderTree(canvas);
      return;
    }
    // Move the scene under a fixed HUD. Overscan keeps the edges covered.
    canvas.save();
    canvas.translate(size.x / 2, size.y / 2);
    canvas.scale(1 + .03 * impact);
    canvas.translate(
      -size.x / 2 + size.x * .010 * impact * sin(95 * run.hit),
      -size.y / 2 + size.y * .004 * impact * sin(70 * run.hit),
    );
    super.renderTree(canvas);
    canvas.restore();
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
  double _follow = 1;
  double _lean = 0;
  @override
  void update(double dt) {
    super.update(dt);
    _follow += (r.x - _follow) * (1 - exp(-10 * dt));
    final turn = player ? r.target - r.x : r.x - _follow;
    _lean += (turn.clamp(-1.0, 1.0) * .19 - _lean) * (1 - exp(-17 * dt));
  }

  @override
  void render(Canvas c) {
    final a = Art(c);
    final x = center(player ? r.x : _follow, 1);
    final feet = player ? y(1) : h * (.94 - .04 * r.immune / 1.5);
    a.at(x, feet, unit, () {
      a.oval(0, 0, player ? 46 - 18 * r.lift : 46, 9, 0x55122339);
      if (r.time > 0 && !(player && r.jump > 0)) {
        for (int i = 0; i < 5; i++) {
          final age = (r.meters * .52 + i * .2) % 1;
          final side = i.isEven ? 1 : -1;
          a.oval(
            side * (8 + 13 * age),
            3 + age * 18,
            5 * (1 - age),
            9 * (1 - age),
            0x66ffffff,
          );
        }
      }
      if (player) {
        if (r.hit > 0)
          a.rect(-w / unit, -h / unit, w * 2 / unit, h * 2 / unit, 0x25ff3636);
        if (r.flash > 0) {
          final t = 1 - r.flash / .55;
          final color = r.lastValue > 0 ? gold : mint;
          final chain = r.lastValue > 0 && r.chainReward > 0;
          final caption = r.lastValue == 0
              ? 'POWER'
              : chain
              ? '×${r.combo}  +${r.chainReward} امتیاز'
              : '+${r.lastValue}';
          final y = -109 - 38 * t;
          final width = chain ? 120.0 : 78.0;
          a.rect(-width / 2, y - 14, width, 28, ink, 14);
          a.label(caption, 0, y, 16, color);
          for (int i = 0; i < 16; i++) {
            final angle = i * pi / 8 + .17;
            final radius = 19 + (i.isEven ? 74 : 55) * t;
            final dx = cos(angle) * radius;
            final dy = -42 + sin(angle) * radius - 62 * t + 96 * t * t;
            final length = 8 * (1 - t);
            a.line(
              dx,
              dy,
              dx + length * cos(angle),
              dy + length * sin(angle),
              max(.1, 3.8 * (1 - t)),
              i % 3 == 0 ? white : color,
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
      c.rotate(_lean);
      a.person(
        player ? g.runner : g.chaser,
        r.meters * .084 + (player ? 0 : .11),
        outfit: player ? g.outfit : 0,
        sliding: player && r.slide > 0,
        jumping: player && r.jump > 0,
      );
    });
  }
}
