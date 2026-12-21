import 'dart:math';
import 'package:flutter/material.dart';
import 'data/profile.dart';
import 'game/vista.dart';

class CampusMenu extends StatelessWidget {
  const CampusMenu(
    this.profile, {
    super.key,
    required this.start,
    required this.shop,
    required this.stats,
    required this.settings,
  });
  final Profile profile;
  final VoidCallback start, shop, stats, settings;

  Widget badge(String label, int number, int symbol) => Expanded(
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: const Color(ink),
        border: Border.all(width: 2, color: const Color(edge)),
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [BoxShadow(color: Color(bark), offset: Offset(0, 3))],
      ),
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 9),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          children: [
            _icon(symbol, 21),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(color: Color(white), fontSize: 14),
            ),
            const SizedBox(width: 10),
            Text(
              '$number',
              style: const TextStyle(color: Color(gold), fontSize: 18),
            ),
          ],
        ),
      ),
    ),
  );
  Widget _icon(int symbol, double size) =>
      CustomPaint(size: Size.square(size), painter: _Symbol(symbol));

  Widget button(
    String text,
    int icon,
    VoidCallback onTap, {
    bool primary = false,
  }) {
    final top = primary ? 0xffffef99 : 0xff7fe4af;
    final body = primary ? 0xffffbd39 : 0xff287263;
    final base = primary ? 0xffc15a25 : 0xff164346;
    return Semantics(
      button: true,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(width: 3, color: const Color(edge)),
          borderRadius: BorderRadius.circular(8),
          color: Color(base),
          boxShadow: const [
            BoxShadow(color: Color(0x66432234), offset: Offset(0, 4)),
          ],
        ),
        padding: const EdgeInsets.only(bottom: 5),
        child: Material(
          color: Color(body),
          borderRadius: BorderRadius.circular(4),
          clipBehavior: Clip.hardEdge,
          child: InkWell(
            onTap: onTap,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(height: 4, color: Color(top)),
                SizedBox(
                  height: primary ? 54 : 69,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: primary
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _icon(icon, 27),
                                const SizedBox(width: 13),
                                Text(
                                  text,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    color: Color(ink),
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _icon(icon, 30),
                                const SizedBox(height: 4),
                                Text(
                                  text,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: Color(white),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xff3d8dc5),
    child: SafeArea(
      child: LayoutBuilder(
        builder: (context, box) {
          final height = max(550.0, box.maxHeight);
          final width = min(box.maxWidth, 520.0);
          final compact = height < 660;
          return SingleChildScrollView(
            child: SizedBox(
              height: height,
              width: box.maxWidth,
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  Positioned.fill(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: _Courtyard(
                          profile.runner,
                          profile.chaser,
                          profile.outfit,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    width: width - 28,
                    child: Row(
                      children: [
                        badge('سکه', profile.coins, 0),
                        badge('رکورد', profile.best, 1),
                      ],
                    ),
                  ),
                  Positioned(
                    top: compact ? 69 : height * .103,
                    child: Semantics(
                      header: true,
                      label: 'SHARIF RUSH',
                      child: CustomPaint(
                        size: Size(
                          min(width * .87, (height - 240) * .71),
                          min(width * .87, (height - 240) * .71) * .51,
                        ),
                        painter: const _Logo(),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: compact ? 10 : height * .035,
                    width: width - 36,
                    child: Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: width * .07,
                          ),
                          child: button('شروع بازی', 2, start, primary: true),
                        ),
                        SizedBox(height: compact ? 9 : 16),
                        Row(
                          children: [
                            Expanded(child: button('فروشگاه', 3, shop)),
                            const SizedBox(width: 8),
                            Expanded(child: button('آمار من', 4, stats)),
                            const SizedBox(width: 8),
                            Expanded(child: button('تنظیمات', 5, settings)),
                          ],
                        ),
                        SizedBox(height: compact ? 8 : 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 6,
                            horizontal: 16,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xed312338),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'چپ و راست برای تغییر مسیر\nبالا برای پرش   |   پایین برای سر خوردن',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                height: 1.55,
                                color: Color(white),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );
}

class _Courtyard extends CustomPainter {
  const _Courtyard(this.runner, this.chaser, this.outfit);
  final int runner, chaser, outfit;
  @override
  void paint(Canvas canvas, Size size) {
    final a = Art(canvas);
    final w = size.width, h = size.height;
    final ground = h - (h < 660 ? 232 : 252 + h * .035);
    final scale = min(w / 192, ground / 150);
    final feet = ground - 10;
    final base = feet - 21 * scale;
    a.rect(0, 0, w, h, 0xff438dc9);
    a.tile(
      'sky0',
      192,
      100,
      0,
      base - 100 * scale,
      w,
      100 * scale + 1,
      (b) => b.sky(0),
    );
    if (h > 700) {
      for (final (x, y) in [(.15, .16), (.23, .24), (.84, .20)]) {
        final cx = w * x, cy = base - (90 + y * 48) * scale;
        for (final s in [-1, 1]) {
          a.rect(cx + (s * 3 - 1.5) * scale, cy, 3 * scale, scale, 0xff39536f);
          a.rect(
            cx + (s * 1.5 - 1) * scale,
            cy + scale,
            2 * scale,
            scale,
            0xff39536f,
          );
        }
      }
    }
    a.rect(0, base, w, h - base, 0xff8ac64b);
    canvas.save();
    canvas.translate(w / 2, base);
    canvas.scale(scale);
    final half = w / scale / 2;
    for (int y = 0; y < (h - base) / scale; y += 2) {
      final x = 15 + y * 1.14;
      a.rect(-x - 3, y, x * 2 + 6, 2, 0xffd48d4c);
      a.rect(-x, y, x * 2, 2, 0xffffcc79);
    }
    final rng = Random(27);
    for (final s in [-1, 1]) {
      for (int j = 0; j < 90; j++) {
        final x = s * (25 + rng.nextDouble() * (half - 24)),
            y = rng.nextInt(95);
        if (x.abs() < 18 + y * 1.14) continue;
        a.rect(x, y, 4, 2, leaf);
        a.rect(x + 1, y - 2, 2, 2, j.isEven ? white : red);
      }
      a.tile(
        'tree0',
        40,
        50,
        s < 0 ? -half - 12 : half - 48,
        -59,
        60,
        75,
        (b) => b.tree(0),
      );
      final x = 29.0 * s;
      a.oval(x, 21, 39, 5, 0x55482c31);
      a.at(
        x,
        20,
        s < 0 ? 0.65 : .79,
        () => a.person(
          s < 0 ? chaser : runner,
          s < 0 ? 0.09 : .32,
          outfit: outfit,
        ),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Courtyard old) =>
      runner != old.runner || chaser != old.chaser || outfit != old.outfit;
}

class _Logo extends CustomPainter {
  const _Logo();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 51);
    final a = Art(canvas);
    void word(
      String text,
      double top,
      double scale,
      int bright,
      int base,
      int shade,
    ) {
      final start = (100 - (text.length * 6 - 1) * scale) / 2;
      for (int layer = 0; layer < 3; layer++) {
        for (int i = 0; i < text.length; i++) {
          final rows = CampusTitle.letters[text[i]]!;
          for (int y = 0; y < 7; y++) {
            for (int x = 0; x < 5; x++) {
              if ((rows[y] & (16 >> x)) == 0) continue;
              final left = start + (i * 6 + x) * scale, dy = top + y * scale;
              if (layer == 0) {
                a.rect(left - 1.6, dy - 1.3, scale + 3.2, scale + 5.4, edge);
              }
              if (layer == 1) {
                a.rect(left, dy + 2.6, scale + .05, scale + .05, shade);
              }
              if (layer == 2) {
                a.rect(
                  left,
                  dy,
                  scale + .05,
                  scale + .05,
                  y < 3 ? bright : base,
                );
              }
            }
          }
        }
      }
    }

    word('SHARIF', 2, 2.52, white, 0xffa4efcf, 0xff238b7f);
    word('RUSH', 24, 3.22, 0xffffec77, 0xffffaf32, 0xffd0532b);
    for (int s in [-1, 1]) {
      for (int i = 0; i < 3; i++) {
        a.rect(50 + s * (43 + i * 2) - 3, 30 + i * 4, 7 - i, 2, white);
      }
      a.rect(50 + s * 42 - 1, 21, 2, 6, gold);
      a.rect(50 + s * 42 - 3, 23, 6, 2, white);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Logo old) => false;
}

class _Symbol extends CustomPainter {
  const _Symbol(this.id);
  final int id;
  static const sprites = [
    [56, 124, 110, 110, 110, 124, 56],
    [62, 127, 107, 62, 28, 8, 62],
    [64, 96, 120, 126, 120, 96, 64],
    [62, 62, 127, 85, 62, 42, 58],
    [1, 1, 13, 13, 109, 109, 127],
    [28, 93, 119, 99, 119, 93, 28],
  ];
  @override
  void paint(Canvas canvas, Size size) {
    final a = Art(canvas);
    canvas.save();
    canvas.scale(size.width / 7);
    for (int y = 0; y < 7; y++) {
      for (int x = 0; x < 7; x++) {
        if (sprites[id][y] & (64 >> x) == 0) continue;
        a.rect(
          x,
          y,
          1,
          1,
          id == 2
              ? ink
              : y < 2
              ? white
              : id == 5
              ? mint
              : gold,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Symbol old) => id != old.id;
}
