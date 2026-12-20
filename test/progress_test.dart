import 'package:flutter_test/flutter_test.dart';
import 'package:sharif_rush/data/profile.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'legacy wallets and top five survive update; totals count finished runs only',
    () async {
      String? saved;
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(Profile.channel, (call) async {
        if (call.method == 'read') return saved;
        saved = call.arguments;
        return true;
      });
      final p = Profile(
        '{"runner":1,"chaser":3,"coins":211,"owned":[0,1,3],"records":[400]}',
      );
      expect(p.rounds, 0);
      p.shake = false;
      p.showGoals = false;
      p.finish(120, meters: 80, roundCoins: 40, chain: 6, completed: 1);
      p.finish(150, meters: 90, roundCoins: 60, chain: 4, completed: 2);
      await p.save();
      final q = await Profile.load();
      expect(
        [q.rounds, q.totalMeters, q.earned, q.longestChain, q.goals],
        [2, 170, 100, 6, 3],
      );
      expect([q.coins, q.runner, q.best], [211, 1, 400]);
      expect(q.owned, contains(1));
      expect(q.shake || q.showGoals, isFalse);
    },
  );
}
