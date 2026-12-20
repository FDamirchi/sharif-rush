import 'package:flutter_test/flutter_test.dart';
import 'package:sharif_rush/audio/rush_sound.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('restore settings, suppress muted effects, pass game states', () async {
    final log = <String>[];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(RushSound.channel, (call) async {
      log.add('${call.method}=${call.arguments}');
      return call.method == 'flags' ? 1 : null;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(RushSound.channel, null);
      RushSound.flags.value = 3;
    });
    await RushSound.load();
    RushSound.state('run');
    RushSound.effect('hit');
    RushSound.toggle(2);
    RushSound.effect('coin');
    RushSound.toggle(1);
    RushSound.state('pause');
    RushSound.state('over');
    await Future<void>.delayed(Duration.zero);
    expect(log, [
      'flags=null',
      'state=run',
      'effects=true',
      'play=coin',
      'music=false',
      'state=pause',
      'state=over',
    ]);
  });
}
