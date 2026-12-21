import '../audio/rush_sound.dart';
import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'vista.dart';
import 'run.dart';
import 'perspective.dart';
import 'pursuit.dart';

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
  final pursuit = Pursuit();
  final countdown = ValueNotifier<int>(3);
  double _readyLeft = 3;
  final hud = ValueNotifier<int>(0);
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    addAll([
      Campus(this),
      Traffic(this, 0),
      Actor(this, true),
      Traffic(this, 1),
      Actor(this, false),
      Traffic(this, 2),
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
    pursuit.record(run);
    run.tick(dt);
    pursuit.record(run);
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
  double y(double depth) => h * Road.height(depth);
  double spacing(double depth) => w * Road.gap(depth);
  double center(double lane, double depth) =>
      w / 2 + (lane - 1) * spacing(depth);
}

class Campus extends Layer {
  Campus(super.g);
  @override
  void render(Canvas c) {
    final art = Art(c);
    art.campus(w, h, r.meters);
    // Keep speed streaks in the margins, away from the three lanes.
    if (r.boost <= 0) return;
    for (int i = 0; i < 10; i++) {
      final progress = (r.meters * .095 + i * .37) % 1;
      final side = i.isEven ? 1 : -1;
      for (int j = 0; j < 6; j++) {
        final t = progress + j * .009;
        final x = w * (.5 + side * (.376 + .16 * t + i % 3 * .02));
        final y = h * (.36 + .63 * t);
        art.rect(
          x,
          y,
          (2 + j * .4) * unit,
          h * .01,
          j < 3 ? 0x65ffdc79 : 0xbafff3ce,
        );
      }
    }
  }
}

class Traffic extends Layer {
  Traffic(super.g, this.band);
  final int band;
  @override
  void render(Canvas c) {
    final a = Art(c);
    for (final d in r.drops.reversed) {
      // Near objects occlude the runner only after passing their feet.
      final layer = d.distance >= 0
          ? 0
          : d.distance >= -Pursuit.gap
          ? 1
          : 2;
      if (layer != band) continue;
      final z = Road.depth(d.distance);
      final scale = unit * Leap.itemScale * Road.scale(z);
      final bob = d.kind.obstacle ? 0.0 : sin(5 * r.time + d.lane) * 3 * scale;
      a.at(
        center(d.lane.toDouble(), z),
        y(z) + bob,
        scale,
        () => a.item(d.kind),
      );
    }
  }
}

class Actor extends Layer {
  Actor(super.g, this.player);
  final bool player;
  double get _lane => player ? r.x : g.pursuit.pose.lane;
  double get _jump => player ? r.jump : g.pursuit.pose.jump;
  double get _slide => player ? r.slide : g.pursuit.pose.slide;
  double _previous = 1;
  double _lean = 0;
  bool _airborne = false;
  double _landing = 0;
  @override
  void update(double dt) {
    super.update(dt);
    if (dt <= 0) return;
    if (_airborne && _jump == 0) {
      _landing = .13;
    } else {
      _landing = max(0.0, _landing - dt);
    }
    _airborne = _jump > 0;
    final turn = player ? r.target - r.x : (_lane - _previous) / (6 * dt);
    _previous = _lane;
    _lean += (turn.clamp(-1.0, 1.0) * .19 - _lean) * (1 - exp(-17 * dt));
  }

  @override
  void render(Canvas c) {
    final a = Art(c);
    final z = player ? 1.0 : Road.depth(-Pursuit.gap);
    final x = center(_lane, z);
    final feet = y(z);
    final lift = Leap.height(_jump);
    final slidePhase = 1 - _slide / Run.slideDuration;
    a.at(x, feet, unit, () {
      a.oval(0, 0, 46 - 18 * lift, 9 - 4 * lift, 0x55122339);
      if (r.time > 0 && _jump == 0) {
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
      if (_slide > 0 || _landing > 0) {
        final intensity = _slide > 0 ? 1.0 : _landing / .13;
        for (int i = 0; i < 12; i++) {
          final age = (r.meters * .34 + i * .19) % 1;
          final side = i.isEven ? 1 : -1;
          final size = (1 - age) * 6 * intensity;
          a.rect(
            side * (13 + 25 * age),
            age * 16 - 4,
            size,
            size,
            i % 3 == 0 ? gold : white,
          );
        }
      }
      if (player && (r.boost > 0 || _lean.abs() > .035 || _slide > 0)) {
        for (int i = 0; i < 6; i++) {
          final t = (r.meters * .21 + i * .37) % 1;
          final dx = (i.isEven ? 1 : -1) * (29 + i * 2.0);
          a.rect(
            dx,
            -18 + 44 * t,
            2,
            5 + 14 * (1 - t),
            i % 3 == 0 ? 0xbaffcc56 : 0xbaffffda,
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
      }
      var peak = player ? Leap.peak : 68.0;
      if (!player && _jump > 0) {
        // Blend in perspective as the follower reaches the same bin.
        for (final d in r.drops) {
          if (!d.cleared || d.kind != Kind.bin) continue;
          final offset = (d.distance + Pursuit.gap).abs();
          final t = (1 - offset / 5).clamp(0.0, 1.0);
          peak += (Leap.peak * Road.scale(z) - peak) * t * t * (3 - 2 * t);
        }
      }
      c.translate(0, -peak * lift);
      final squash = _jump == 0 ? sin(pi * _landing / .13) : 0.0;
      c.scale(1 + .06 * squash, 1 - .115 * squash);
      if (player && r.shield) {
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
      c.rotate(_lean);
      a.person(
        player ? g.runner : g.chaser,
        r.meters * .084 + (player ? 0 : .11),
        rear: true,
        phase: Leap.phase(_jump),
        slidePhase: slidePhase,
        outfit: player ? g.outfit : 0,
        sliding: _slide > 0,
        jumping: _jump > 0,
      );
    });
  }
}
