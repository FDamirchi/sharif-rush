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
  bool shake = true, showGoals = true;
  int rounds = 0, totalMeters = 0, earned = 0, longestChain = 0, goals = 0;
  static const outfits = ['دانشجویی', 'موج آبی', 'غروب', 'شب نئونی'];
  static const outfitPrices = [0, 90, 160, 250];
  int outfit = 0;
  final wardrobe = {0};
  bool wear(int id) {
    if (id < 0 || id >= outfits.length) return false;
    if (!wardrobe.contains(id)) {
      if (coins < outfitPrices[id]) return false;
      coins -= outfitPrices[id];
      wardrobe.add(id);
    }
    outfit = id;
    return true;
  }

  final owned = {0, 3};
  final records = <int>[];
  int get best => records.isEmpty ? 0 : records.first;
  Profile([String? raw]) {
    if (raw == null) return;
    final map = jsonDecode(raw) as Map<String, dynamic>;
    shake = map['shake'] ?? true;
    showGoals = map['showGoals'] ?? true;
    rounds = map['rounds'] ?? 0;
    totalMeters = map['totalMeters'] ?? 0;
    earned = map['earned'] ?? 0;
    longestChain = map['longestChain'] ?? 0;
    goals = map['goals'] ?? 0;
    wardrobe.addAll(List<int>.from(map['wardrobe'] ?? []));
    final selected = map['outfit'] ?? 0;
    if (wardrobe.contains(selected) &&
        selected is int &&
        selected >= 0 &&
        selected < outfits.length)
      outfit = selected;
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
      'outfit': outfit,
      'wardrobe': wardrobe.toList(),
      'shake': shake,
      'showGoals': showGoals,
      'rounds': rounds,
      'totalMeters': totalMeters,
      'earned': earned,
      'longestChain': longestChain,
      'goals': goals,
    });
    return _writes = _writes.catchError((Object _) {}).then((_) async {
      if (await channel.invokeMethod<bool>('write', json) != true)
        throw StateError('Save failed');
    });
  }

  void finish(
    int score, {
    int meters = 0,
    int roundCoins = 0,
    int chain = 0,
    int completed = 0,
  }) {
    rounds++;
    totalMeters += meters;
    earned += roundCoins;
    longestChain = max(longestChain, chain);
    goals += completed;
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
