import 'dart:math';
import 'package:flutter/painting.dart';
import 'run.dart';

const ink = 0xff162744,
    white = 0xfffff8e6,
    gold = 0xffffc349,
    mint = 0xff39ddba,
    red = 0xfffa5954;
const coats = [
  0xff1774df,
  0xffe84981,
  0xff16ac8a,
  0xff3d5570,
  0xff9358c4,
  0xffec6a27,
];

class Art {
  Art(this.c);
  final Canvas c;
  final p = Paint();
  void rect(num x, num y, num w, num h, int color, [double r = 0]) {
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x.toDouble(), y.toDouble(), w.toDouble(), h.toDouble()),
        Radius.circular(r),
      ),
      p..color = Color(color),
    );
  }

  void dot(num x, num y, num radius, int color) => c.drawCircle(
    Offset(x.toDouble(), y.toDouble()),
    radius.toDouble(),
    p..color = Color(color),
  );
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

  void person(int id, double t, {bool sliding = false, bool jumping = false}) {
    final stride = jumping ? .8 : sin(t * (id.isEven ? 15 : 16));
    final coat = coats[id];
    c.save();
    if (sliding) {
      c.scale(1.15, .51);
      c.skew(-.19, 0);
    }
    for (final side in [-1, 1]) {
      final foot = side * (7 + stride * 4);
      final rise = max(0.0, side * stride * 12);
      rect(foot - 5, -27, 10, 24 - rise, ink, 4);
      rect(foot - 6, -8 - rise, 13, 8, white, 3);
      rect(foot - 6, -5 - rise, 13, 4, coat, 2);
      dot(side * 15, -32 + stride * side * 8, 6, 0xffe6a16c);
      rect(side * 15 - 5, -50 + stride * side * 6, 10, 18, coat, 5);
    }
    rect(-14, -53, 28, 30, coat, 8);
    rect(-12, -47, 24, 24, ink, 6);
    rect(-10, -45, 20, 20, id < 3 ? gold : 0xff708eac, 5);
    rect(-8, -35, 16, 8, id < 3 ? 0xffe98130 : ink, 3);
    rect(-5, -41, 10, 3, white, 1);
    dot(0, -62, 15, 0xffe7a26e);
    dot(0, -66, 16, id == 4 ? 0xffb7bbc4 : ink);
    if (id == 1) {
      dot(12, -76, 8, ink);
      dot(16, -69, 4, gold);
    }
    if (id == 0 || id == 3 || id == 5) {
      rect(-17, -78, 34, 13, coat, 6);
      rect(-18, -69, 36, 5, id == 3 ? gold : white, 2);
    }
    if (id == 2) {
      rect(-19, -71, 6, 15, gold, 3);
      rect(13, -71, 6, 15, gold, 3);
    }
    c.restore();
  }

  void item(Kind k) {
    rect(-23, -4, 46, 9, 0x44142338, 5);
    if (k == Kind.crate) {
      rect(-23, -35, 46, 35, 0xff934625, 4);
      rect(-20, -32, 40, 26, 0xffe59342, 3);
      rect(-5, -32, 10, 14, white);
      rect(-16, -15, 12, 6, ink);
    } else if (k == Kind.gate) {
      for (final x in [-30, 24]) {
        rect(x, -68, 6, 68, ink, 2);
      }
      rect(-33, -70, 66, 23, red, 4);
      for (final x in [-20, 0, 20]) {
        rect(x - 2, -66, 4, 10, white);
        c.drawPath(
          Path()
            ..moveTo(x - 7.0, -59)
            ..lineTo(x + 7.0, -59)
            ..lineTo(x.toDouble(), -52)
            ..close(),
          p..color = const Color(white),
        );
      }
    } else if (k == Kind.bin) {
      rect(-21, -53, 42, 53, ink, 6);
      rect(-18, -47, 36, 40, 0xff278372, 3);
      rect(-25, -57, 50, 10, 0xff16485a, 4);
      for (final x in [-10, 0, 10]) {
        rect(x - 2, -38, 4, 23, ink, 2);
      }
    } else {
      dot(0, -22, 23, 0x50fff1a7);
      dot(0, -22, 19, k.value == 0 ? mint : gold);
      dot(0, -22, 16, white);
      switch (k) {
        case Kind.notes:
        case Kind.book:
          rect(-9, -33, 18, 22, k == Kind.book ? red : 0xff91d8ff, 3);
          rect(-7, -33, 2, 22, ink);
          rect(-3, -28, 9, 3, ink);
          rect(-3, -22, 7, 2, ink);
        case Kind.coffee:
          dot(7, -22, 6, ink);
          dot(7, -22, 3, white);
          rect(-10, -30, 17, 18, 0xff914638, 4);
          rect(-11, -31, 19, 4, ink, 2);
        case Kind.phone:
        case Kind.laptop:
          final w = k == Kind.phone ? 14 : 23;
          rect(-w / 2, -32, w, 21, ink, 3);
          rect(2 - w / 2, -30, w - 4, 14, mint, 2);
          if (w > 14) rect(-14, -14, 28, 4, ink, 2);
        case Kind.card:
          rect(-13, -31, 26, 18, 0xff4076cf, 3);
          dot(-6, -23, 4, white);
          rect(0, -26, 10, 3, gold);
          rect(0, -20, 7, 2, white);
        default:
          label(
            k == Kind.shield
                ? 'S'
                : k == Kind.magnet
                ? 'M'
                : '×2',
            0,
            -22,
            17,
            ink,
          );
      }
    }
  }
}
