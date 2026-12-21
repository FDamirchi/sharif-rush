import 'dart:collection';
import 'run.dart';

/// Record poses in road metres so increasing speed cannot desynchronise
/// a jump from the obstacle. No game state is written by the follower.
typedef Pose = ({double meters, double lane, double jump, double slide});

class Pursuit {
  static const gap = 5.65;
  final _trail = ListQueue<Pose>();
  Pose pose = (meters: -gap, lane: 1, jump: 0, slide: 0);
  void record(Run run) {
    final current = (
      meters: run.meters,
      lane: run.x,
      jump: run.jump,
      slide: run.slide,
    );
    if (_trail.isNotEmpty && _trail.last.meters == current.meters)
      _trail.removeLast();
    _trail.add(current);
    final at = run.meters - gap;
    while (_trail.length > 1 && _trail.elementAt(1).meters <= at) {
      _trail.removeFirst();
    }
    final a = _trail.first;
    if (at < a.meters) return;
    if (_trail.length == 1) {
      pose = a;
      return;
    }
    final b = _trail.elementAt(1);
    final t = (at - a.meters) / (b.meters - a.meters);
    double timer(double x, double y) => y > x ? x : x + (y - x) * t;
    pose = (
      meters: at,
      lane: a.lane + (b.lane - a.lane) * t,
      jump: timer(a.jump, b.jump),
      slide: timer(a.slide, b.slide),
    );
  }
}
