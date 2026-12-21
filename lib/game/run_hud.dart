import 'run.dart';
import 'package:flutter/material.dart';
import 'mission_widgets.dart';
import 'scene.dart';
import 'vista.dart';

class RunHud extends StatelessWidget {
  const RunHud(
    this.game, {
    super.key,
    required this.onPause,
    required this.showGoals,
  });
  final RushGame game;
  final VoidCallback onPause;
  final bool showGoals;

  Widget counter(String label, int n, int color) => Expanded(
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        children: [
          Text(
            '$n',
            style: TextStyle(height: 1.15, fontSize: 18, color: Color(color)),
          ),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'RushLatin',
              fontFamilyFallback: const ['RushFarsi'],
              fontSize: 11,
              height: 1.5,
              color: Color(0xffffeabd),
            ),
          ),
        ],
      ),
    ),
  );

  Widget tag(IconData icon, String name, double fraction, int tint) =>
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(ink),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 14, color: Color(tint)),
                const SizedBox(width: 4),
                Text(
                  name,
                  style: const TextStyle(color: Color(white), fontSize: 12),
                ),
              ],
            ),
            SizedBox(
              width: 49,
              child: LinearProgressIndicator(
                value: fraction.clamp(0, 1).toDouble(),
                color: Color(tint),
                minHeight: 2,
                backgroundColor: const Color(0xff815340),
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Align(
      alignment: Alignment.topCenter,
      child: ValueListenableBuilder<int>(
        valueListenable: game.hud,
        builder: (context, _, child) {
          final r = game.run;
          return ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  margin: const EdgeInsets.fromLTRB(9, 7, 9, 6),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: const Color(ink),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: const Color(0xfff3a653)),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: onPause,
                        tooltip: 'توقف',
                        icon: const Icon(
                          Icons.pause_rounded,
                          color: Color(white),
                        ),
                      ),
                      Flexible(
                        child: FittedBox(
                          child: Row(
                            children: [
                              for (int i = 0; i < 3; i++)
                                Icon(
                                  Icons.favorite,
                                  size: 17,
                                  color: Color(i < r.lives ? red : 0xff86615a),
                                ),
                            ],
                          ),
                        ),
                      ),
                      counter('امتیاز', r.score, white),
                      counter('متر', r.meters.floor(), mint),
                      counter('سکه', r.coins, gold),
                    ],
                  ),
                ),
                if (showGoals) MissionStrip(r.missions, r.time),
                IgnorePointer(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (r.combo >= 2)
                          tag(
                            Icons.bolt,
                            'زنجیره ${r.combo}',
                            r.comboLeft / Run.comboWindow,
                            gold,
                          ),
                        if (r.shield) tag(Icons.shield, 'سپر', 1, mint),
                        if (r.magnet > 0)
                          tag(
                            Icons.attractions,
                            'آهنربا ${r.magnet.ceil()}',
                            r.magnet / 8,
                            0xff85c9ff,
                          ),
                        if (r.boost > 0)
                          tag(
                            Icons.star,
                            '×۲  ${r.boost.ceil()}',
                            r.boost / 10,
                            0xffff86b3,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}
