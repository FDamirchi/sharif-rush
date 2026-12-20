import 'dart:math';
import 'package:flutter/material.dart';
import 'run.dart';

const ink = 0xff11203b,
    white = 0xfffff8e9,
    gold = 0xffffc136,
    mint = 0xff55efcc,
    red = 0xffff4f50;
const coats = [
  0xff316eff,
  0xfffc426d,
  0xff03b690,
  0xff314566,
  0xff9958db,
  0xffff6626,
];

class Art {
  Art(this.c);
  final Canvas c;
  final p = Paint();
  Paint fill(int color) => p
    ..shader = null
    ..color = Color(color)
    ..style = PaintingStyle.fill;
  void rect(num x, num y, num w, num h, int color, [double r = 0]) {
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x.toDouble(), y.toDouble(), w.toDouble(), h.toDouble()),
        Radius.circular(r),
      ),
      fill(color),
    );
  }

  void dot(num x, num y, num radius, int color) => c.drawCircle(
    Offset(x.toDouble(), y.toDouble()),
    radius.toDouble(),
    fill(color),
  );
  void oval(double x, double y, double w, double h, int color) => c.drawOval(
    Rect.fromCenter(center: Offset(x, y), width: w, height: h),
    fill(color),
  );
  void line(double x, double y, double u, double v, double width, int color) {
    c.drawLine(
      Offset(x, y),
      Offset(u, v),
      fill(color)
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  void poly(List<num> coords, int color) {
    final path = Path()..moveTo(coords[0].toDouble(), coords[1].toDouble());
    for (int i = 2; i < coords.length; i += 2) {
      path.lineTo(coords[i].toDouble(), coords[i + 1].toDouble());
    }
    c.drawPath(path..close(), fill(color));
  }

  void grad(
    double x,
    double y,
    double w,
    double h,
    int first,
    int last, [
    double r = 0,
  ]) {
    final box = Rect.fromLTWH(x, y, w, h);
    c.drawRRect(
      RRect.fromRectAndRadius(box, Radius.circular(r)),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(first), Color(last)],
        ).createShader(box),
    );
  }

  void label(String s, double x, double y, double size, int color) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          fontFamily: 'Campus',
          fontFamilyFallback: const ['Farsi'],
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

  void person(
    int id,
    double t, {
    bool sliding = false,
    bool jumping = false,
    int outfit = 0,
  }) {
    final phase = t * (id.isEven ? 15 : 16);
    final stride = jumping ? .83 : sin(phase);
    final suit = id < 3 ? outfit : 0;
    final coat = [coats[id], 0xff00c8e8, 0xffff5c32, 0xff9453f6][suit];
    final pack = [0xffffde54, 0xffe6ffff, 0xffffdb64, 0xff70ffd4][suit];
    final trim = [0xffed5923, 0xff1762ce, 0xffdc2363, 0xff273175][suit];
    c.save();
    if (sliding) {
      c.scale(1.16, .54);
      c.skew(-.28, 0);
    }
    c.translate(stride * 1.6, -stride.abs() * 3);
    c.rotate(stride * .033);
    for (final side in [-1.0, 1.0]) {
      final foot = side * 9 + stride * 3;
      final rise = jumping
          ? (side > 0 ? 13.0 : 5.0)
          : max(0.0, side * stride * 13);
      final knee = side * (7 + rise * .43);
      final hip = side * 5;
      final bend = -17 - rise * .25;
      for (final outline in [true, false]) {
        final width = outline ? 13.0 : 8.0;
        final color = outline ? ink : 0xff304c77;
        line(hip, -28, knee, bend, width, color);
        line(knee, bend, foot, -6 - rise, width, color);
      }
      line(hip, -25, knee, bend, 2, 0xff537ab0);
      rect(foot - 7, -10 - rise, 15, 12, ink, 5);
      rect(foot - 5, -9 - rise, 11, 8, white, 3);
      rect(foot - 4, -6 - rise, 9, 4, 0xfffc6135, 1.5);
      final hand = side * (jumping ? 24 : 19);
      final hy = jumping ? -57.0 : -33 + stride * side * 9;
      final elbow = side * (jumping ? 19.0 : 21 + 2 * cos(phase));
      final ey = jumping ? -50.0 : -40 + side * stride * 4;
      for (final outline in [true, false]) {
        final width = outline ? 14.0 : 10.0;
        final color = outline ? ink : coat;
        line(side * 10, -49, elbow, ey, width, color);
        line(elbow, ey, hand, hy, width, color);
      }
      dot(hand, hy, 5, ink);
      dot(hand, hy, 3.8, 0xffe7a067);
    }
    rect(-17, -56, 34, 35, ink, 10);
    grad(-15, -54, 30, 30, coat, 0xff203459, 9);
    rect(-17, -56, 34, 11, coat, 5);
    rect(-14, -49, 28, 30, ink, 7);
    grad(
      -12,
      -47,
      24,
      26,
      id < 3 ? pack : 0xff5d7fab,
      id < 3 ? trim : 0xff34455e,
      6,
    );
    rect(-10, -34, 20, 11, ink, 4);
    rect(-9, -32, 18, 8, id < 3 ? trim : coat, 3);
    rect(-8, -32, 16, 2, white, 1);
    poly([-3, -43, 3, -43, 1, -40, 4, -40, -3, -35, -1, -39, -4, -39], white);
    if (suit > 0) {
      for (final side in [-1.0, 1.0]) {
        line(side * 15, -48, side * 15, -30, 2, pack);
      }
      if (suit == 1) {
        for (final x in [-5.0, 0.0, 5.0]) {
          line(x - 1, -26, x + 1, -30, 2, white);
        }
      } else if (suit == 2) {
        dot(0, -28, 3, pack);
      } else {
        poly([-7, -31, 0, -28, 7, -31, 0, -25], mint);
      }
    }
    for (final side in [-1, 1]) {
      dot(16 * side, -63, 5, ink);
      dot(16 * side, -63, 3, 0xffec9e6d);
    }
    rect(-18, -83, 36, 29, ink, 11);
    grad(
      -16,
      -81,
      32,
      25,
      id == 4 ? 0xffd7e6ef : 0xff3f3651,
      id == 4 ? 0xff8193ad : 0xff1a1830,
      10,
    );
    if (id == 1) {
      dot(12, -83, 10, ink);
      dot(12, -83, 7, 0xff47304b);
      rect(6, -79, 12, 4, gold, 2);
    }
    if (id == 0 || id == 3 || id == 5) {
      rect(-19, -87, 38, 21, ink, 9);
      grad(
        -17,
        -85,
        34,
        18,
        id == 3 ? 0xff577397 : coat,
        id == 3 ? 0xff182843 : 0xff202848,
        9,
      );
      line(-11, -79, -6, -82, 2.4, 0x88ffffff);
      rect(-20, -72, 40, 7, ink, 3);
      rect(-18, -71, 36, 4, id == 3 ? gold : white, 2);
      rect(-5, -73, 10, 5, ink, 2);
      rect(-3, -72, 6, 2, gold, 1);
    }
    if (id == 2 || id == 5) {
      for (final x in [-20, 14]) {
        rect(x, -74, 7, 15, ink, 3);
        rect(x + 1, -72, 5, 10, gold, 2);
      }
    }
    c.restore();
  }

  void item(Kind k) {
    oval(0, 0, 50, 10, 0x55152849);
    if (k == Kind.crate) {
      rect(-26, -37, 52, 37, ink, 4);
      rect(-24, -34, 48, 31, 0xffdd632a, 3);
      rect(-21, -31, 42, 24, 0xff983d2b, 2);
      line(-19, -29, 19, -9, 5, 0xffffa237);
      line(19, -29, -19, -9, 5, 0xffffb341);
      rect(-23, -35, 46, 5, 0xffffdd71, 2);
      for (final x in [-21, 21]) {
        dot(x, -4, 1.5, ink);
      }
    } else if (k == Kind.gate) {
      for (final x in [-31, 24]) {
        rect(x, -65, 7, 65, ink, 3);
        rect(x + 1, -45, 3, 42, 0xffaebfce, 1);
        rect(x - 4, -6, 15, 7, ink, 2);
      }
      rect(-35, -73, 70, 29, ink, 5);
      grad(-33, -71, 66, 24, 0xffff8740, 0xffe52338, 4);
      for (final x in [-21, 0, 21]) {
        poly([
          x - 8,
          -65,
          x,
          -59,
          x + 8,
          -65,
          x + 8,
          -59,
          x,
          -52,
          x - 8,
          -59,
        ], white);
      }
    } else if (k == Kind.bin) {
      rect(-21, -55, 42, 55, ink, 6);
      grad(-18, -50, 36, 43, 0xff49c2a8, 0xff086575, 4);
      rect(-25, -60, 50, 12, ink, 4);
      rect(-23, -58, 46, 6, mint, 3);
      for (final x in [-10, 0, 10]) {
        rect(x - 2, -38, 4, 23, 0xff135366, 2);
      }
      rect(-19, -47, 38, 5, gold);
    } else {
      final special = k.value == 0;
      final accent = special ? mint : gold;
      dot(0, -24, 25, special ? 0x553bf8d6 : 0x55ffdc52);
      dot(0, -24, 21, ink);
      dot(0, -24, 19, accent);
      dot(0, -24, 16, white);
      line(-13, -36, -8, -39, 2, white);
      poly([
        17,
        -49,
        19,
        -43,
        24,
        -41,
        19,
        -39,
        17,
        -34,
        15,
        -39,
        10,
        -41,
        15,
        -43,
      ], white);
      c.save();
      c.translate(0, -24);
      c.rotate(-.16);
      switch (k) {
        case Kind.notes:
        case Kind.book:
          rect(-10, -12, 20, 24, ink, 3);
          rect(-8, -10, 16, 20, k == Kind.book ? red : 0xff91d8ff, 2);
          rect(-5, -10, 2, 20, ink);
          rect(-1, -6, 7, 3, white);
          rect(-1, 0, 6, 2, ink);
        case Kind.coffee:
          dot(8, -1, 6, ink);
          dot(8, -1, 3, white);
          rect(-10, -8, 18, 19, ink, 4);
          rect(-8, -6, 14, 15, 0xffa4512e, 3);
          rect(-11, -10, 20, 4, ink, 2);
          dot(-1, 1, 3, white);
        case Kind.phone:
        case Kind.laptop:
          final w = k == Kind.phone ? 14 : 23;
          rect(-w / 2, -11, w, 22, ink, 3);
          rect(2 - w / 2, -9, w - 4, 15, 0xff53caff, 2);
          line(-3, -3, 1, -7, 2, white);
          if (w > 14) rect(-14, 7, 28, 4, ink, 2);
        case Kind.card:
          rect(-13, -9, 26, 18, 0xff4076cf, 3);
          dot(-6, -1, 4, white);
          rect(0, -4, 10, 3, gold);
          rect(0, 2, 7, 2, white);
        case Kind.shield:
          poly([-11, -9, 0, -12, 11, -9, 9, 4, 0, 13, -9, 4], 0xff315aea);
          poly([0, -9, 7, -7, 6, 3, 0, 9], 0xff50c8ff);
        case Kind.magnet:
          c.drawArc(
            const Rect.fromLTWH(-9, -7, 18, 17),
            0,
            pi,
            false,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 6
              ..color = const Color(red),
          );
          for (final x in [-12, 6]) {
            rect(x, -10, 6, 12, red);
            rect(x, -11, 6, 5, ink);
          }
        default:
          label('×2', 0, 0, 17, ink);
      }
      c.restore();
    }
  }

  // Paint sky and skyline in a 390 x 265 design space.
  void skyline(double width, double height, double meters) {
    c.save();
    c.scale(width / 390, height / 265);
    final zone = (meters ~/ 240) % 3;
    final evening = zone == 2;
    grad(
      0,
      0,
      390,
      265,
      [0xff269eee, 0xffca7489, 0xff241c59][zone],
      [0xfffff0b3, 0xffffdc7e, 0xffbd749c][zone],
    );
    for (final r in [75, 53, 35]) {
      dot(288, 159, r, r == 35 ? 0xffffefae : 0x33fffac4);
    }
    if (evening) {
      for (int i = 1; i < 35; i++) {
        dot(i * 67 % 387, i * 43 % 132, 1.1, white);
      }
    }
    for (int i = 0; i < 4; i++) {
      final x = (i * 138 + meters * .31) % 540 - 70;
      final y = 125.0 + (i * 33 % 46);
      rect(x - 48, y, 96, 7, 0x88ffffff, 5);
      oval(x - 10, y, 48, 20, 0xaaffffff);
      oval(x + 11, y, 34, 11, 0xaaffffff);
    }
    for (int i = 0; i < 5; i++) {
      final x = 94.0 * i - 40 - (meters * .12 % 94);
      final y = 148.0 + ((i + (meters * .12 / 94).floor()) * 17) % 30;
      poly([x - 91, 235, x, y, x + 87, 235], evening ? 0xff584379 : 0xff7babc2);
      poly([
        x,
        y,
        x + 87,
        235,
        x + 46,
        235,
        x + 9,
        y + 29,
        x - 6,
        y + 22,
      ], evening ? 0xff453a70 : 0xff5084aa);
      poly([
        x - 31,
        y + 30,
        x,
        y,
        x + 25,
        y + 25,
        x + 6,
        y + 17,
        x + 2,
        y + 22,
        x - 5,
        y + 15,
      ], 0xffeefaff);
    }
    for (int i = 0; i < 25; i++) {
      final x = i * 18.0 - (meters * .34 % 18);
      final y = 206.0 - ((i + (meters * .34 / 18).floor()) * 11 % 21);
      rect(x, y, 18, 70, evening ? 0xff27335a : 0xff477d99);
      rect(x + 4, y + 3, 4, 8, evening ? gold : 0xff85b3bf);
    }
    for (final mirror in [false, true]) {
      c.save();
      if (mirror) {
        c.translate(390, 0);
        c.scale(-1, 1);
      }
      poly([0, 160, 103, 206, 103, 265, 0, 265], 0xff934844);
      poly([0, 166, 99, 209, 99, 265, 0, 265], 0xffeb8955);
      for (int i = 0; i < 5; i++) {
        final x = i * 20.0;
        final scale = 1 - i * .11;
        for (int j = 0; j < 3; j++) {
          final y = 181 + x * .35 + j * 26 * scale;
          rect(x, y, 14, 18 * scale, ink, 1);
          rect(x + 2, y + 2, 11, 13 * scale, evening ? gold : 0xff417aa0, 1);
          rect(x + 7, y, 2, 18 * scale, ink);
        }
      }
      poly([0, 156, 107, 202, 107, 208, 0, 166], 0xffffd097);
      for (int i = 0; i < 4; i++) {
        dot(62 + i * 24, 255, 20 + i % 2 * 6, 0xff11655d);
        dot(57 + i * 24, 246, 15, 0xff36a876);
      }
      c.restore();
    }
    // Twin angular masonry piers, central sign and flag.
    rect(193, 149, 3, 61, ink);
    for (int i = 0; i < 3; i++) {
      rect(196, 149 + i * 6, 30, 6, [0xff008960, white, red][i]);
    }
    for (final x in [119.0, 243.0]) {
      rect(x, 198, 28, 67, 0xff6a3434);
      rect(x + 3, 198, 18, 67, 0xffe0834f);
      rect(x + 7, 200, 5, 65, 0xffffc675);
      for (int j = 0; j < 7; j++) {
        rect(x + 3, 204 + j * 9, 18, 1, 0x55482c31);
      }
      rect(x - 4, 193, 35, 9, 0xffffbd72, 2);
    }
    rect(113, 200, 164, 29, ink, 4);
    rect(115, 201, 160, 3, gold, 1);
    label(
      ['دانشگاه صنعتی شریف', 'دانشکده کامپیوتر', 'کتابخانه مرکزی'][zone],
      195,
      215,
      14,
      white,
    );
    rect(145, 229, 100, 36, 0xff344258);
    grad(152, 230, 86, 35, 0xffbfdfdc, 0xffffdf93);
    for (final x in [154, 227]) {
      dot(x, 250, 10, 0xff286568);
      rect(x - 1, 251, 3, 14, ink);
    }
    c.restore();
  }

  void campus(double width, double height, double meters) {
    final top = height * .335;
    skyline(width, top, meters);
    c.save();
    c.translate(width / 2, top);
    c.scale(width / 390, height * .425 / 340);
    grad(-195, 0, 390, 535, 0xff75c958, 0xff127764);
    double gap(double z) => 390 * (.096 + .158 * z);
    void band(double a, double b, double s, double e, int color) {
      poly([
        a * gap(s),
        340 * s,
        b * gap(s),
        340 * s,
        b * gap(e),
        340 * e,
        a * gap(e),
        340 * e,
      ], color);
    }

    band(-2.01, 2.01, 0, 1.58, 0xffd79365);
    band(-1.91, 1.91, 0, 1.58, 0xffffce89);
    band(-1.61, 1.61, 0, 1.58, ink);
    band(-1.52, 1.52, 0, 1.58, 0xff414c68);
    band(-.5, .5, 0, 1.58, 0xff485673);
    for (final x in [-1.46, 1.46]) {
      band(x - .012, x + .012, 0, 1.58, 0xffffc670);
    }
    for (int i = -1; i < 16; i++) {
      final z = (i + meters % 4 / 4) * 4 / 42;
      final start = max(z, 0.0);
      if (z + .095 < 0) continue;
      for (final x in [-1.565, 1.565]) {
        band(x - .044, x + .044, start, z + .094, white);
        if (z + .048 > 0) band(x - .044, x + .044, start, z + .048, 0xfffb6149);
      }
      if (z + .048 > 0) {
        for (final x in [-.5, .5]) {
          band(x - .015, x + .015, start, z + .048, 0xaafff8de);
        }
      }
      for (final side in [-1.0, 1.0]) {
        band(
          1.63 * side,
          1.91 * side,
          start,
          z + .095 > start ? start + .004 : start,
          0x88604542,
        );
      }
    }
    for (int i = 0; i < 9; i++) {
      final z = (i + meters % 8 / 8) * 8 / 42;
      final n = (meters / 8).floor() - i;
      for (final s in [-1.0, 1.0]) {
        final x = s * 2.08 * gap(z);
        if (x.abs() > 252) continue;
        final k = .42 + z * .82;
        at(x, 340 * z, k, () {
          c.scale(s, 1);
          oval(4, -1, 76, 15, 0x55243448);
          if (n % 3 == 0) {
            rect(-4, -117, 8, 117, ink, 4);
            rect(-8, -16, 16, 16, ink, 3);
            line(0, -110, -19, -124, 6, ink);
            rect(-38, -128, 24, 10, ink, 4);
            rect(-36, -122, 20, 5, 0xffffefae, 2);
            rect(-2, -95, 4, 37, 0xff7792a5);
            rect(3, -91, 30, 48, 0xff126bbd, 2);
            poly([3, -43, 18, -54, 33, -43, 33, -35, 3, -35], 0xff308e7c);
            c.save();
            c.translate(18, -73);
            c.scale(s, 1);
            label('S', 0, 0, 21, white);
            c.restore();
          } else {
            rect(-6, -62, 13, 63, 0xff733c37, 4);
            rect(-5, -52, 4, 51, 0xffcc8050, 2);
            dot(2, -65, 30, 0xff084f54);
            dot(-10, -76, 25, 0xff168263);
            dot(11, -82, 28, 0xff23a674);
            dot(-4, -99, 22, 0xff66c951);
            dot(-12, -105, 11, 0xffb3e955);
            dot(18, -91, 8, 0xff82d553);
            line(-24, -5, -30, -15, 4, 0xff0a7758);
            line(-23, -4, -20, -14, 4, 0xff0a7758);
          }
        });
      }
    }
    c.restore();
  }
}

class RushBanner extends CustomPainter {
  RushBanner(this.runner, this.chaser, {this.outfit = 0});
  final int outfit;
  final int runner, chaser;
  @override
  void paint(Canvas canvas, Size size) {
    final a = Art(canvas);
    canvas.save();
    canvas.clipRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(20)),
    );
    canvas.scale(size.width / 300, size.height / 150);
    canvas.translate(0, -88);
    a.skyline(300, 192, 0);
    a.rect(0, 192, 300, 48, 0xff139a70);
    a.poly([110, 192, 190, 192, 302, 240, -2, 240], 0xffffc768);
    a.poly([116, 192, 184, 192, 275, 240, 25, 240], 0xff445374);
    for (final x in [104.0, 194.0]) {
      a.oval(x, 224, 69, 11, 0x990c244a);
      a.at(
        x,
        224,
        x == 104 ? 1.09 : 1.26,
        () => a.person(
          x == 104 ? chaser : runner,
          x == 104 ? .06 : .3,
          outfit: outfit,
        ),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(RushBanner old) =>
      old.runner != runner || old.chaser != chaser || old.outfit != outfit;
}
