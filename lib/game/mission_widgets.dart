import 'package:flutter/material.dart';
import 'missions.dart';

class MissionStrip extends StatelessWidget {
  const MissionStrip(this.missions, this.time, {super.key});
  final Missions missions;
  final double time;
  @override
  Widget build(BuildContext context) {
    final goal = missions.next;
    final reward = missions.notice(time);
    if (goal == null && reward == 0) return const SizedBox.shrink();
    final text = reward > 0
        ? 'مأموریت کامل شد  |  $reward سکه جایزه'
        : '${goal!.title}   ${goal.value} از ${goal.target}   |   ${goal.reward} سکه';
    return IgnorePointer(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.only(
            top: 0,
            bottom: 4,
            left: 18,
            right: 18,
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 340),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xf0462838),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    text,
                    style: TextStyle(
                      fontFamily: 'RushLatin',
                      fontFamilyFallback: const ['RushFarsi'],
                      fontSize: 14,
                      color: Color(reward > 0 ? 0xffffc349 : 0xfffff8e6),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: reward > 0 ? 1 : goal!.fraction,
                  color: const Color(0xffa4ea99),
                  backgroundColor: const Color(0xff815340),
                  minHeight: 3,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MissionSummary extends StatelessWidget {
  const MissionSummary(this.missions, {super.key});
  final Missions missions;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 14),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xff613837),
      borderRadius: BorderRadius.circular(4),
    ),
    child: Column(
      children: [
        Text(
          'مأموریت‌ها  |  ${missions.earned} سکه جایزه',
          style: const TextStyle(color: Color(0xffffc349)),
        ),
        for (final g in missions.goals)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                Icon(
                  g.complete
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: g.complete ? const Color(0xffa4ea99) : Colors.white54,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(g.title, style: const TextStyle(fontSize: 12)),
                ),
                Text(
                  '${g.value} از ${g.target}',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
