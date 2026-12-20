import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';

class Profile {
  static const names = ['نیما', 'رها', 'مانی', 'نگهبان', 'استاد', 'مربی'];
  static const prices = [0, 150, 300, 0, 180, 360];
  static const channel = MethodChannel('ir.campus.sharif_rush.profile');
  static Future<Profile> load() async =>
      Profile(await channel.invokeMethod<String>('read'));
  int coins = 0, runner = 0, chaser = 3;
  final owned = {0, 3};
  final records = <int>[];
  int get best => records.isEmpty ? 0 : records.first;
  Profile([String? raw]) {
    if (raw == null) return;
    final map = jsonDecode(raw) as Map<String, dynamic>;
    coins = map['coins'];
    runner = map['runner'];
    chaser = map['chaser'];
    owned.addAll(List<int>.from(map['owned']));
    records.addAll(List<int>.from(map['records']));
  }
  Future<void> _writes = Future.value();
  Future<void> save() {
    final json = jsonEncode({
      'coins': coins,
      'runner': runner,
      'chaser': chaser,
      'owned': owned.toList(),
      'records': records,
    });
    return _writes = _writes.catchError((Object _) {}).then((_) async {
      if (await channel.invokeMethod<bool>('write', json) != true)
        throw StateError('Save failed');
    });
  }

  void finish(int score) {
    records.add(max(0, score));
    records.sort((a, b) => b.compareTo(a));
    if (records.length > 5) records.removeLast();
  }

  bool choose(int id) {
    if (!owned.contains(id)) {
      if (coins < prices[id]) return false;
      coins -= prices[id];
      owned.add(id);
    }
    if (id < 3) {
      runner = id;
    } else {
      chaser = id;
    }
    return true;
  }
}
