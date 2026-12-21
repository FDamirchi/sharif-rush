import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'run.dart';
import 'perspective.dart';

const ink = 0xff412637,
    white = 0xfffff3d0,
    gold = 0xffffca59,
    mint = 0xffa4ea99,
    red = 0xffff635b;
const edge = 0xff301e34, bark = 0xff784135, sun = 0xffffdf88, leaf = 0xff317252;
const coats = [
  0xff388cc7,
  0xffe25265,
  0xff229576,
  0xff495573,
  0xff9461aa,
  0xffee7738,
];

class Art {
  Art(this.c);
  final Canvas c;
  final p = Paint()
    ..isAntiAlias = false
    ..filterQuality = FilterQuality.none;
  void rect(num x, num y, num w, num h, int color, [double r = 0]) {
    c.drawRect(
      Rect.fromLTWH(x.toDouble(), y.toDouble(), w.toDouble(), h.toDouble()),
      p..color = Color(color),
    );
  }

  void dot(num x, num y, num radius, int color) {
    for (int i = -radius.floor(); i <= radius.floor(); i++) {
      final d = sqrt(max(0, radius * radius - i * i)).round();
      rect(x - d, y + i, d * 2 + 1, 1, color);
    }
  }

  void oval(double x, double y, double w, double h, int color) {
    rect(x - w * .5, y - h * .28, w, h * .56, color);
    rect(x - w * .36, y - h * .5, w * .72, h * .22, color);
    rect(x - w * .36, y + h * .28, w * .72, h * .22, color);
  }

  void line(double x, double y, double u, double v, double width, int color) =>
      rect(x, y, width, width, color);
  void label(String s, double x, double y, double size, int color) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          fontFamily: 'RushLatin',
          fontFamilyFallback: const ['RushFarsi'],
          fontSize: size,
          color: Color(color),
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.rtl,
    )..layout();
    tp.paint(c, Offset(x - tp.width / 2, y - tp.height / 2));
    tp.dispose();
  }

  void at(double x, double y, double scale, void Function() draw) {
    c.save();
    c.translate(x, y);
    c.scale(scale);
    draw();
    c.restore();
  }

  // Fixed-size scenery is rasterized once. Moving props share these textures.
  static final _tiles = <String, ui.Image>{};
  void tile(
    String key,
    int w,
    int h,
    double x,
    double y,
    double dw,
    double dh,
    void Function(Art) draw,
  ) {
    final image = _tiles.putIfAbsent(key, () {
      final rec = ui.PictureRecorder();
      draw(Art(Canvas(rec)));
      final picture = rec.endRecording();
      final result = picture.toImageSync(w, h);
      picture.dispose();
      return result;
    });
    c.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
      Rect.fromLTWH(x, y, dw, dh),
      p..color = Colors.white,
    );
  }

  void tree(int type) {
    final colors = [
      [0xff214b47, 0xff2b7151, 0xff579643, 0xff97c745, 0xffdbdf60],
      [0xff66354b, 0xffb14738, 0xffeb732f, 0xffffae39, 0xffffde69],
      [0xff213651, 0xff31536b, 0xff418183, 0xff66b692, 0xffa7d995],
    ][type];
    final rand = Random(32);
    rect(17, 21, 7, 28, ink);
    rect(18, 28, 5, 20, bark);
    rect(18, 34, 2, 12, 0xffca7644);
    for (int i = 0; i < 5; i++) {
      rect(13 + i, 33 + i, 3, 3, ink);
      rect(23 + i, 37 - i, 3, 3, ink);
      rect(16 - i, 46 + i ~/ 2, 9 + i * 2, 2, bark);
    }
    const clumps = [
      (10, 25, 9),
      (28, 25, 10),
      (19, 29, 9),
      (32, 19, 7),
      (9, 17, 7),
      (22, 18, 10),
      (18, 10, 9),
    ];
    for (final (x, y, r) in clumps) {
      dot(x, y, r + 1, colors[0]);
    }
    for (final (x, y, r) in clumps) {
      dot(x, y, r, colors[1]);
      dot(x - 1, y - 2, r - 2, colors[2]);
      for (int i = 0; i < 24; i++) {
        final dx = rand.nextInt(r * 2 - 4) - r + 2,
            dy = rand.nextInt(r) - r + 2;
        if (dx * dx + dy * dy > r * r - 3) continue;
        rect(x + dx, y + dy, 3, 2, colors[dy < -3 ? 3 : 2]);
        rect(x + dx, y + dy - 1, 2, 1, colors[dy < -4 ? 4 : 3]);
      }
    }
  }

  void sky(int season) {
    final night = season == 2;
    final palette = [
      [0xff489edb, 0xff8ad9eb, 0xffffe6af, 0xff7ca9be, 0xff537e95],
      [0xff955da2, 0xffff9072, 0xffffd383, 0xffb46975, 0xff784d68],
      [0xff23224e, 0xff425298, 0xffdd94aa, 0xff464a85, 0xff30365c],
    ][season];
    final rng = Random(10);
    for (int i = 0; i < 25; i++) {
      final k = i < 13 ? 0 : 1;
      rect(
        0,
        i * 4,
        192,
        4,
        Color.lerp(
          Color(palette[k]),
          Color(palette[k + 1]),
          (i - k * 13) / 13,
        )!.toARGB32(),
      );
    }
    if (night) {
      for (int i = 0; i < 68; i++) {
        rect(rng.nextInt(192), rng.nextInt(67), 1, 1, white);
      }
    }
    dot(143, 53, 14, 0x33fff4aa);
    dot(143, 53, 10, night ? white : 0xffffed9b);
    for (final (x, y) in [(6, 44), (51, 56), (113, 40), (165, 59), (1, 62)]) {
      for (int i = 0; i < 7; i++) {
        final h = 2 + rng.nextInt(8);
        rect(x + i * 5, y - h, 8, h, night ? 0xff7779ab : 0xfffff3ce);
      }
      rect(x - 5, y, 48, 2, night ? 0xff636596 : 0xffffd398);
      rect(x + 8, y + 3, 19, 1, white);
    }
    for (int j = 0; j < 2; j++) {
      for (int x = 0; x < 192; x++) {
        final peak = (((x + 17 + j * 26) % 73) - 36).abs();
        final y = 55 + peak * 2 ~/ 3 + j * 11 + rng.nextInt(3);
        rect(x, y, 1, 100 - y, palette[3 + j]);
        if (j == 0 && peak < 12)
          rect(x, y, 1, 1 + rng.nextInt(5), night ? 0xff9288bf : white);
      }
    }
    for (int x = 0; x < 192; x += 3) {
      final h = rng.nextInt(13) + 7;
      for (int y = 0; y < h; y++) {
        rect(
          x - y ~/ 4,
          98 - h + y,
          1 + 2 * (y ~/ 4),
          1,
          night ? 0xff233154 : 0xff346462,
        );
      }
    }
    // Terracotta wings and a central clock tower with a vaulted passage.
    final window = season == 0 ? 0xff70bec8 : 0xffffda68;
    void hall(int x, int y, int w) {
      rect(x, y, w, 100 - y, ink);
      rect(x + 1, y + 1, w - 2, 98 - y, 0xffb65d43);
      rect(x + 2, y + 2, w - 5, 94 - y, 0xffe59156);
      for (int i = 0; i < w; i++) {
        rect(
          x + rng.nextInt(w - 4) + 1,
          y + 1 + rng.nextInt(96 - y),
          3,
          1,
          i.isEven ? 0xffcb7144 : 0xffffbe70,
        );
      }
      for (int i = x + 4; i < x + w - 5; i += 8) {
        for (int j = y + 4; j < 96; j += 10) {
          rect(i - 1, j - 1, 6, 8, bark);
          rect(i, j, 4, 6, 0xff334762);
          rect(i, j + 1, 3, 4, window);
          rect(i, j + 2, 4, 1, 0xff575467);
          rect(i - 1, j + 6, 6, 1, sun);
        }
      }
      for (int i = 0; i < 7; i++) {
        rect(x - 3 + i, y - i, w + 6 - i * 2, 1, ink);
        rect(
          x - 1 + i,
          y - i,
          w + 2 - i * 2,
          1,
          i.isEven ? 0xff913645 : 0xffd35238,
        );
      }
      rect(x - 2, y + 1, w + 4, 1, sun);
    }

    hall(23, 81, 146);
    hall(64, 76, 64);
    hall(84, 62, 24);
    rect(95, 42, 1, 15, ink);
    rect(96, 42, 9, 5, red);
    rect(103, 44, 4, 4, 0xffce3440);
    for (int i = 0; i <= 12; i++) {
      rect(96 - i, 47 + i, 1 + 2 * i, 1, ink);
      if (i > 1) rect(97 - i, 47 + i, i, 1, 0xffeb6241);
    }
    dot(96, 72, 8, ink);
    dot(96, 72, 7, gold);
    dot(96, 72, 6, white);
    rect(95, 68, 1, 5, ink);
    rect(96, 72, 4, 1, ink);
    for (int r = 10; r >= 8; r--) {
      final color = r == 10
          ? bark
          : r == 9
          ? sun
          : ink;
      dot(96, 93, r, color);
      rect(96 - r, 93, 2 * r + 1, 7, color);
    }
    for (final x in [-12, 13, 39, 116, 140, 164]) {
      at(
        x.toDouble(),
        x == 39 || x == 116 ? 67 : 54,
        x == 39 || x == 116 ? 0.65 : .93,
        () => tree(season),
      );
    }
  }

  void campus(double width, double height, double meters) {
    final season = (meters ~/ 240) % 3;
    final top = height * Road.top;
    tile('sky$season', 192, 100, 0, 0, width, top + .5, (a) => a.sky(season));
    c.save();
    c.translate(width / 2, top);
    c.scale(width / 192, height * Road.span / 166);
    rect(-96, 0, 192, 261, [0xff89bd49, 0xffcd9945, 0xff406779][season]);
    double gap(double y) => 192 * Road.gap(y / 166);
    tile('path', 192, 261, -96, 0, 192, 261, (a) {
      for (int y = 0; y < 261; y += 2) {
        final g = gap(y.toDouble());
        for (final (k, color) in [
          (1.68, 0xff724638),
          (1.63, 0xffffdb8d),
          (1.53, 0xffc8824a),
          (1.47, 0xffefb96a),
        ]) {
          final x = (g * k).round();
          a.rect(96 - x, y, x * 2, 2, color);
        }
      }
    });
    for (final (i, z) in Road.rows(meters, 3.8)) {
      final y = z * 166, g = 192 * Road.gap(z), scale = Road.scale(z);
      final end = 166 * Road.depth(i * 3.8 - meters - 1.6);
      for (int s in [-1, 1]) {
        // Trace the short painted stripe along its lane, even in the foreground.
        for (int dy = 0; dy < end - y; dy++) {
          final x = (s * gap(y + dy) * .5).round();
          rect(x - scale, y + dy, 2 * scale, 1, 0xffd99350);
          rect(x - scale, y + dy, scale, 1, 0xffffdb85);
        }
        rect(s * g * 1.57 - scale, y, 3 * scale, scale, bark);
        final x = s * g * (.12 + (i * 17 % 13) / 10);
        rect(x, y + 3 * scale, 4 * scale, scale, 0xffdc9956);
        rect(x - 2 * scale, y + 4 * scale, 2 * scale, scale, 0xffffd47d);
        for (int j = 0; j < 4; j++) {
          final f = s * (g * 1.7 + scale * (5 + (i * 13 + j * 23) % 85));
          if (f.abs() > 101) continue;
          rect(f, y, 5 * scale, 2 * scale, leaf);
          rect(f + 2 * scale, y - 2 * scale, scale, 3 * scale, leaf);
          rect(
            f + scale,
            y - 3 * scale,
            3 * scale,
            2 * scale,
            j.isEven ? white : 0xffff8470,
          );
          rect(f + 2 * scale, y - 2 * scale, scale, scale, gold);
        }
      }
    }
    for (final (i, z) in Road.rows(meters, 9)) {
      final y = z * 166;
      final scale = min(1.0, y / 6) * Road.scale(z) * 1.24;
      if (scale == 0) continue;
      for (int s in [-1, 1]) {
        final x = s * (gap(y) * 1.69 + scale * 11);
        if (i.isEven) {
          oval(x, y, 31 * scale, 6 * scale, 0x55343536);
          tile(
            'tree$season',
            40,
            50,
            x - 20 * scale,
            y - 50 * scale,
            40 * scale,
            50 * scale,
            (a) => a.tree(season),
          );
        } else {
          at(x - s * 7 * scale, y, scale, () {
            rect(-2, -30, 4, 30, ink);
            rect(-1, -30, 1, 30, bark);
            rect(-4, -2, 8, 2, ink);
            rect(-5, -39, 10, 11, ink);
            rect(-4, -38, 8, 8, gold);
            rect(-3, -37, 5, 6, white);
            rect(-6, -40, 12, 2, ink);
            rect(-3, -42, 6, 2, bark);
            rect(-1, -44, 2, 2, ink);
            if (season != 0) dot(0, -34, 11, 0x33ffed88);
          });
        }
      }
    }
    if (season != 0)
      rect(-96, 0, 192, 261, season == 1 ? 0x22db5239 : 0x55403a82);
    c.restore();
  }

  void person(
    int id,
    double t, {
    bool sliding = false,
    bool jumping = false,
    bool rear = false,
    double phase = .5,
    double slidePhase = .5,
    int outfit = 0,
  }) {
    final tuck = jumping ? sin(phase * pi) : 0.0;
    final step = sin(t * (id.isEven ? 15 : 16));
    final stride = (3 * (step * (1 - tuck) + tuck)).round();
    final suit = id < 3 ? outfit : 0;
    final coat = [coats[id], 0xff34c8ed, 0xffff7548, 0xff8848d7][suit];
    final trim = [gold, white, 0xffffdc54, 0xff63ffdd][suit];
    final shade = Color.lerp(Color(coat), const Color(edge), .44)!.toARGB32();
    final hair = [
      0xff713739,
      0xff9f4042,
      0xff412337,
      0xff472739,
      0xffb3a5a4,
      0xffad6034,
    ][id];
    const skin = 0xffffbd80;
    c.save();
    if (sliding) {
      // A low knee slide, with a tucked head, trailing sole and planted hand.
      final settle = min(
        1.0,
        min(slidePhase * 7, (1 - slidePhase) * 6),
      ).clamp(0.0, 1.0);
      final up = ((1 - settle) * 5).round();
      c.scale(3, 3);
      rect(-9, -5, 18, 5, edge);
      rect(-8, -4, 15, 3, 0xff435271);
      rect(-10, -4, 7, 4, edge);
      rect(-9, -3, 5, 2, white);
      rect(-9, -2, 4, 1, red);
      rect(4, -6, 6, 5, edge);
      rect(5, -5, 4, 2, 0xff65789a);
      rect(-6, -9 - up, 14, 7 + up, edge);
      rect(-5, -8 - up, 12, 5 + up, coat);
      rect(-8, -8 - up, 4, 6, edge);
      rect(-7, -7 - up, 2, 4, shade);
      rect(7, -7 - up, 4, 6 + up, edge);
      rect(8, -6 - up, 2, 3 + up, coat);
      rect(8, -3, 3, 2, skin);
      rect(-6, -13 - up, 12, 7, edge);
      rect(-4, -14 - up, 8, 2, edge);
      rect(-5, -12 - up, 10, 5, hair);
      rect(-3, -13 - up, 6, 1, hair);
      if (id == 2 || id == 3 || id == 5) {
        rect(-6, -13 - up, 12, 3, coat);
        rect(-6, -11 - up, 12, 1, trim);
      } else {
        rect(-4, -12 - up, 4, 1, 0xffd48558);
        if (id == 1)
          for (final x in [-7, 5]) {
            rect(x, -11 - up, 2, 5, hair);
            rect(x, -11 - up, 2, 1, red);
          }
      }
      rect(-4, -8 - up, 9, 6, edge);
      rect(-3, -7 - up, 7, 4, id < 3 ? bark : shade);
      rect(-3, -7 - up, 7, 1, id < 3 ? 0xffdc8242 : coat);
      rect(-2, -5 - up, 5, 1, trim);
      c.restore();
      return;
    }
    c.scale(3.3, 3.3);
    c.translate(0, -step.abs() * (1 - tuck));
    for (int s in [-1, 1]) {
      final x = s * (3 + stride.abs() ~/ 2);
      final rise = max(0, stride * s) + (tuck * 2).round();
      rect(x - 2, -9, 5, 9 - rise, edge);
      rect(x - 1, -9, 3, 7 - rise, 0xff486085);
      rect(x - 2, -4 - rise, 6, 4, edge);
      rect(x - 1, -3 - rise, 4, 2, white);
      rect(x, -3 - rise, 3, 1, red);
      final hand = s * (7 + (tuck * 2).round() + stride.abs() ~/ 3);
      final y = -11 + s * stride - (tuck * (6 + s * stride)).round();
      rect(hand - 2, min(y, -14), 5, (y + 14).abs() + 4, edge);
      rect(hand - 1, min(y, -13), 3, (y + 13).abs() + 2, coat);
      rect(hand - 1, y + 1, 3, 2, skin);
      rect(hand - 1, y, 3, 1, trim);
    }
    rect(-6, -16, 13, 10, edge);
    rect(-5, -15, 11, 8, shade);
    rect(-4, -14, 8, 6, coat);
    rect(-5, -9, 11, 1, trim);
    rect(-5, -12, 1, 3, shade);
    rect(5, -12, 1, 3, shade);
    rect(-4, -15, 9, 3, trim);
    rect(0, -12, 1, 3, edge);
    rect(-3, -14, 1, 4, white);
    rect(3, -14, 1, 4, white);
    rect(-7, -23, 15, 7, edge);
    rect(-5, -24, 11, 10, edge);
    rect(-6, -22, 13, 5, 0xffde815d);
    rect(-5, -22, 11, 7, skin);
    rect(-4, -21, 9, 5, 0xffffd6a0);
    for (int s in [-1, 1]) {
      rect(s * 3 - (s > 0 ? 1 : 0), -20, 2, 3, edge);
      rect(s * 3 - (s > 0 ? 1 : 0), -20, 1, 1, white);
      rect(s * 4 - 1, -17, 2, 1, 0xffe57a64);
    }
    rect(0, -16, 1, 1, bark);
    rect(-7, -25, 15, 5, edge);
    rect(-5, -27, 11, 6, edge);
    rect(-6, -24, 13, 3, hair);
    rect(-4, -26, 9, 4, hair);
    rect(-6, -23, 2, 5, hair);
    rect(5, -23, 2, 5, hair);
    rect(-2, -22, 2, 2, hair);
    rect(0, -22, 2, 1, hair);
    rect(-3, -25, 4, 1, 0xffd98758);
    if (id == 0) {
      rect(1, -28, 3, 3, edge);
      rect(-7, -26, 3, 2, edge);
      rect(-5, -24, 2, 2, 0xffa7563b);
      rect(-3, -25, 2, 1, 0xffe6a054);
      rect(2, -24, 3, 1, 0xff975037);
      rect(-8, -23, 2, 1, edge);
      rect(4, -27, 2, 2, hair);
    }
    if (id == 1) {
      for (int s in [-1, 1]) {
        rect(s * 8 - 1, -23, 3, 9, edge);
        rect(s * 8, -22, 1, 7, hair);
        rect(s * 7 - 1, -24, 3, 3, red);
        rect(s * 7, -24, 1, 1, white);
      }
    }
    if (id == 2 || id == 3 || id == 5) {
      rect(-7, -26, 15, 5, edge);
      rect(-5, -28, 11, 3, edge);
      rect(-6, -25, 13, 3, coat);
      rect(-4, -27, 9, 3, coat);
      rect(-8, -23, 17, 2, edge);
      rect(-7, -23, 15, 1, trim);
      rect(-1, -26, 3, 2, white);
    }
    if (id == 4 || id == 2) {
      rect(-6, -20, 13, 1, edge);
      for (int x in [-5, 1]) {
        rect(x, -20, 5, 4, ink);
        rect(x + 1, -19, 3, 2, 0xff74b8ce);
        rect(x + 1, -19, 1, 1, white);
      }
    }
    if (id == 3 || id == 4) {
      rect(-2, -16, 5, 1, hair);
      rect(-3, -15, 2, 1, hair);
      rect(2, -15, 2, 1, hair);
    }
    if (rear) {
      // The forward-facing portraits remain in the menu and shop.
      rect(-6, -22, 13, 6, hair);
      rect(-5, -17, 11, 2, edge);
      rect(-4, -17, 9, 1, hair);
      for (int x in [-5, -2, 2, 4]) {
        rect(x, -19, 1, 2, 0x55261029);
      }
      if (id == 2 || id == 3 || id == 5) {
        rect(-8, -23, 17, 2, edge);
        rect(-7, -23, 15, 2, coat);
        rect(-3, -23, 7, 2, edge);
        rect(-2, -22, 5, 1, trim);
      }
      rect(-4, -14, 9, 8, edge);
      rect(-3, -13, 7, 6, id < 3 ? bark : shade);
      rect(-3, -13, 7, 2, id < 3 ? 0xffdc8242 : coat);
      rect(-2, -10, 5, 2, trim);
      rect(0, -12, 1, 2, white);
    }
    c.restore();
  }

  void item(Kind k) {
    oval(0, 0, 45, 8, 0x55422e37);
    c.save();
    c.scale(Leap.pixelSize, Leap.pixelSize);
    void box(int x, int y, int w, int h, int color) {
      rect(x - 1, y - 1, w + 2, h + 2, edge);
      rect(x, y, w, h, color);
    }

    if (k == Kind.crate) {
      box(-8, -12, 16, 12, bark);
      for (int x = -7; x < 8; x += 4) {
        rect(x, -11, 3, 10, 0xffa7502d);
      }
      for (int y = 0; y < 10; y++) {
        for (int s in [-1, 1]) {
          rect((y - 5) * s - 1, -11 + y, 3, 1, 0xfff5933b);
        }
      }
      for (int y in [-12, -2]) {
        rect(-8, y, 16, 2, 0xffef8c31);
        rect(-8, y, 16, 1, sun);
        for (int x in [-7, 6]) {
          rect(x, y, 1, 1, ink);
        }
      }
    } else if (k == Kind.gate) {
      for (int x in [-10, 8]) {
        box(x, -18, 2, 18, 0xff67829b);
        rect(x, -13, 1, 11, white);
        box(x - 1, -2, 4, 2, ink);
      }
      box(-11, -24, 22, 9, 0xffd2323d);
      rect(-11, -24, 22, 1, sun);
      for (int x in [-8, -1, 6]) {
        for (int i = -2; i <= 2; i++) {
          rect(x + i, -20 - i.abs(), 1, 3, white);
        }
      }
    } else if (k == Kind.bin) {
      // Each character is one square of the bin sprite.
      const sprite = [
        '......######......',
        '.....##mmmm##.....',
        '..####dddddd####..',
        '.#wwwwwwwwwwwwmm#.',
        '#wmmmmmmmmmmmmggg#',
        '#gggggggggggggddd#',
        '.################.',
        '..#mgggggggggdd#..',
        '..#wmmmmmmmmmgd#..',
        '..#mgggggggggdd#..',
        '..#mg#######gdd#..',
        '..#mg#yyyyy#gdd#..',
        '..#mg#yy#yy#gdd#..',
        '..#mg#y###y#gdd#..',
        '..#mg#yyyyy#gdd#..',
        '..#mg#######gdd#..',
        '...#mgdggdggdd#...',
        '...#mgdggdggdd#...',
        '...#ggggggggdd#...',
        '...#dddddddddd#...',
        '...############...',
        '...#ww#....#ww#...',
        '...####....####...',
      ];
      const palette = {
        '#': edge,
        'w': 0xffcbffd4,
        'm': 0xff67e49c,
        'g': 0xff219a79,
        'd': 0xff155363,
        'y': gold,
      };
      assert(sprite.length == Leap.binRows);
      for (int y = 0; y < sprite.length; y++) {
        for (int x = 0; x < sprite[y].length; x++) {
          final color = palette[sprite[y][x]];
          if (color != null) rect(x - 9, y - sprite.length, 1, 1, color);
        }
      }
    } else {
      final special = k.value == 0;
      dot(0, -9, 9, edge);
      dot(0, -9, 8, special ? mint : gold);
      dot(0, -9, 7, white);
      rect(7, -20, 1, 5, white);
      rect(5, -18, 5, 1, white);
      rect(-9, -16, 2, 2, white);
      switch (k) {
        case Kind.notes:
          box(-3, -14, 7, 10, white);
          for (int y = -12; y <= -6; y += 2) {
            rect(-2, y, 5, 1, 0xff5285ad);
          }
          rect(-2, -14, 3, 1, red);
        case Kind.book:
          box(-4, -13, 9, 9, 0xffc73145);
          rect(-2, -13, 1, 8, gold);
          rect(-3, -6, 8, 2, white);
          rect(0, -11, 4, 1, white);
        case Kind.coffee:
          box(3, -11, 3, 4, white);
          box(-4, -12, 8, 7, 0xffc66532);
          rect(-4, -12, 8, 1, ink);
          rect(-3, -10, 6, 3, gold);
          rect(-2, -15, 1, 2, bark);
          rect(1, -16, 1, 3, bark);
        case Kind.phone:
          box(-3, -14, 7, 11, ink);
          rect(-2, -13, 5, 7, 0xff39bed7);
          rect(-1, -12, 2, 2, white);
          rect(0, -5, 1, 1, white);
        case Kind.laptop:
          box(-4, -13, 9, 7, 0xff457ce0);
          rect(-3, -12, 5, 1, mint);
          box(-5, -5, 11, 1, 0xffa0bcda);
        case Kind.card:
          box(-6, -12, 13, 7, 0xff53bdad);
          rect(-6, -11, 13, 2, ink);
          rect(-4, -8, 3, 2, gold);
          rect(1, -7, 4, 1, white);
        case Kind.shield:
          for (int i = 0; i < 11; i++) {
            final d = min(5, 10 - i);
            rect(-d, -14 + i, 2 * d + 1, 1, ink);
            if (d > 0) rect(1 - d, -14 + i, 2 * d - 1, 1, 0xff367dce);
          }
          rect(-1, -12, 2, 6, white);
          rect(-3, -10, 6, 2, white);
        case Kind.magnet:
          box(-5, -13, 11, 9, red);
          rect(-2, -14, 5, 7, ink);
          rect(-1, -14, 3, 6, white);
          for (int x in [-5, 3]) {
            rect(x, -13, 3, 3, 0xff447ab2);
          }
        case Kind.boost:
          for (int y = -14; y < -4; y++) {
            final x = y < -9 ? -11 - y : -9 - y;
            rect(x - 2, y, 5, 1, bark);
            rect(x - 1, y, 3, 1, 0xffff8737);
          }
          rect(-5, -10, 11, 2, ink);
        default:
          break;
      }
    }
    c.restore();
  }
}

class RushBanner extends CustomPainter {
  RushBanner(this.runner, this.chaser, {this.outfit = 0});
  final int runner, chaser, outfit;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width / 192, size.height / 96);
    final a = Art(canvas);
    a.tile('sky0', 192, 100, 0, -29, 192, 100, (b) => b.sky(0));
    a.rect(0, 71, 192, 25, 0xff85b83b);
    for (int i = 0; i < 25; i++) {
      a.rect(78 - 3 * i, 71 + i, 36 + 6 * i, 1, 0xffe6a95c);
      a.rect(81 - 3 * i, 71 + i, 30 + 6 * i, 1, 0xffffd681);
    }
    for (int s in [-1, 1]) {
      for (int j = 0; j < 20; j++) {
        final x = 96 + s * (35 + (j * 17) % 61), y = 73 + j % 17;
        a.rect(x, y, 3, 2, leaf);
        a.rect(x + 1, y - 2, 2, 2, j.isEven ? white : red);
      }
      a.tile('tree0', 40, 50, s < 0 ? -14 : 145, 6, 61, 76, (b) => b.tree(0));
      final x = 96 + s * 27.0;
      a.oval(x, 91, 36, 5, 0x55482c31);
      a.at(
        x,
        90,
        s < 0 ? 0.55 : .66,
        () => a.person(s < 0 ? chaser : runner, .1, outfit: outfit),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(RushBanner old) =>
      old.runner != runner || old.chaser != chaser || old.outfit != outfit;
}

class Backdrop extends CustomPainter {
  const Backdrop();
  @override
  void paint(Canvas canvas, Size size) {
    final a = Art(canvas);
    a.campus(size.width, size.height, 24);
    a.rect(0, 0, size.width, size.height, 0x43213332);
  }

  @override
  bool shouldRepaint(Backdrop old) => false;
}

class CampusTitle extends CustomPainter {
  const CampusTitle();
  // Seven rows of five pixels, most significant bit on the left.
  static const letters = {
    'S': [15, 16, 16, 14, 1, 1, 30],
    'H': [17, 17, 17, 31, 17, 17, 17],
    'A': [14, 17, 17, 31, 17, 17, 17],
    'R': [30, 17, 17, 30, 20, 18, 17],
    'I': [31, 4, 4, 4, 4, 4, 31],
    'F': [31, 16, 16, 30, 16, 16, 16],
    'U': [17, 17, 17, 17, 17, 17, 14],
  };
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 67, size.height / 12);
    final a = Art(canvas);
    const text = 'SHARIFRUSH';
    for (int i = 0; i < text.length; i++) {
      final rows = letters[text[i]]!;
      for (int y = 0; y < 7; y++) {
        for (int x = 0; x < 5; x++) {
          if ((rows[y] & (16 >> x)) == 0) continue;
          final left = 2 + i * 6 + x + (i >= 6 ? 4 : 0);
          final bright = i < 6 ? mint : gold;
          a.rect(left, y + 3, 1, 2, i < 6 ? 0xff3d885e : 0xffc45b29);
          a.rect(left, y + 2, 1, 1, y == 0 ? white : bright);
        }
      }
    }
    a.rect(39, 1, 1, 4, white);
    a.rect(38, 2, 3, 1, white);
    a.rect(37, 7, 1, 3, gold);
    a.rect(36, 8, 3, 1, gold);
    canvas.restore();
  }

  @override
  bool shouldRepaint(CampusTitle old) => false;
}
