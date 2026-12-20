import '../audio/rush_sound.dart';
import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'art.dart';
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
      } else if (run.shield != shield || run.magnet > previousMagnet ||
          run.boost > previousBoost || (run.flash > previousFlash && run.lastValue == 0)) {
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
  double y(double depth) => h * (.27 + .49 * depth);
  double spacing(double depth) => w * (.117 + .137 * depth);
  double center(double lane, double depth) =>
      w / 2 + (lane - 1) * spacing(depth);
  double depth(double distance) => 1 - distance / Run.horizon;
}

class Campus extends Layer {
  Campus(super.g);
  @override
  void render(Canvas c) {
    final a = Art(c);
    final zone = (r.meters ~/ 240) % 3;
    final sky = [0xff80dafe, 0xffffba85, 0xffacaff5][zone];
    a.rect(0, 0, w, h, sky);
    a.dot(w * .77, h * .15, 32 * unit, 0xffffedaa);
    for (int i = 0; i < 4; i++) {
      final x = ((w * .34 * i + r.meters * .24) % (w * 1.35)) - w * .15;
      final cy = h * (i.isEven ? .145 : .19);
      a.rect(x - 37 * unit, cy, 75 * unit, 10 * unit, 0xafffffff, 10);
      a.dot(x, cy, 13 * unit, 0xafffffff);
    }
    for (int i = 0; i < 12; i++) {
      a.dot(
        w * i / 10,
        h * .27,
        unit * (40 + 15 * sin(i + r.meters * .012)),
        0xff559ca0,
      );
    }
    a.rect(0, h * .27, w, h * .73, 0xff68c78e);
    a.at(w / 2, h * .275, unit, () {
      for (final x in [-175, 75]) {
        a.rect(x, -67, 100, 67, 0xffd68153);
        a.rect(x - 3, -70, 106, 6, white);
        for (int i = 0; i < 4; i++) {
          for (int j = 0; j < 3; j++) {
            a.rect(x + 8 + i * 23, -60 + j * 19, 14, 13, ink, 2);
            a.rect(x + 8 + i * 23, -60 + j * 19, 14, 4, 0xff72baca);
          }
        }
      }
      a.rect(-83, -55, 166, 55, 0xfffbc080);
      a.rect(-65, -27, 130, 27, ink);
      a.rect(-87, -60, 174, 7, white, 2);
      a.rect(-76, -50, 152, 21, ink, 5);
      a.label(
        ['دانشگاه صنعتی شریف', 'دانشکده کامپیوتر', 'کتابخانه مرکزی'][zone],
        0,
        -40,
        13,
        white,
      );
      a.rect(-2, -92, 3, 33, ink);
      a.rect(1, -91, 25, 15, white);
      a.rect(1, -91, 25, 5, 0xff23a477);
      a.rect(1, -81, 25, 5, red);
    });
    void strip(double left, double right, double top, double end, int color) {
      c.drawPath(
        Path()
          ..moveTo(center(left, top), y(top))
          ..lineTo(center(right, top), y(top))
          ..lineTo(center(right, end), y(end))
          ..lineTo(center(left, end), y(end))
          ..close(),
        Paint()..color = Color(color),
      );
    }

    strip(-.67, 2.67, 0, 1.51, 0xfff9d8a2);
    strip(-.52, 2.52, 0, 1.51, 0xff37465f);
    strip(.5, 1.5, 0, 1.51, 0xff3d4d68);
    for (int i = 0; i < 15; i++) {
      final z = (i + r.meters % 5 / 5) * .103;
      for (final lane in [.5, 1.5]) {
        strip(lane - .018, lane + .018, z, z + .055, 0xffa4bad0);
      }
      for (final lane in [-.6, 2.6]) {
        strip(lane - .067, lane + .067, z, z + .053, 0xffed7856);
      }
    }
    for (int i = 0; i < 7; i++) {
      final z = (i + r.meters % 10 / 10) * .24;
      for (final lane in [-.94, 2.94]) {
        a.at(center(lane, z), y(z), unit * (.45 + z * .55), () {
          a.rect(-22, -5, 50, 12, 0x44224444, 6);
          a.rect(-6, -62, 12, 63, 0xff80463a, 4);
          a.dot(0, -62, 26, 0xff157563);
          a.dot(-6, -77, 23, 0xff22a46e);
          a.dot(-9, -87, 14, 0xff7cda74);
        });
      }
    }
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
