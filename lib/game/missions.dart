import 'dart:math';

class Goal {
  Goal(this.title, this.target, this.reward);
  final String title;
  final int target;
  final int reward;
  int _value = 0;
  int get value => _value;
  bool get complete => value == target;
  double get fraction => value / target;

  int _advance(int current) {
    if (complete) return 0;
    _value = current.clamp(0, target).toInt();
    return complete ? reward : 0;
  }
}

/// One instance per Run. Rewards are returned only on the completion tick.
class Missions {
  final clean = Goal('متر بدون از دست دادن جان', 70, 20);
  final items = Goal('آیتم جمع کن', 8, 30);
  final distance = Goal('متر بدو', 200, 40);
  late final List<Goal> goals = List.unmodifiable([clean, items, distance]);
  int _collected = 0;
  double _lastHit = 0;
  int earned = 0;
  double _noticeUntil = 0;
  int _noticeReward = 0;
  int get completed => goals.where((g) => g.complete).length;
  Goal? get next {
    for (final g in goals) {
      if (!g.complete) return g;
    }
    return null;
  }

  void collect() => _collected++;
  void loseLife(double meters) => _lastHit = meters;
  int notice(double time) => time < _noticeUntil ? _noticeReward : 0;

  int advance(double meters, double time) {
    final payment =
        clean._advance(max(0, (meters - _lastHit).floor())) +
        items._advance(_collected) +
        distance._advance(meters.floor());
    if (payment > 0) {
      earned += payment;
      _noticeReward = payment;
      _noticeUntil = time + 1.8;
    }
    return payment;
  }
}
