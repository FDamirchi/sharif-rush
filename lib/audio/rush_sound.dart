import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class RushSound {
  static const channel = MethodChannel('ir.campus.sharif_rush.audio');
  static final flags = ValueNotifier<int>(3);
  static Future<void> _call(String method, [Object? value]) async {
    try {
      final result = await channel.invokeMethod<Object?>(method, value);
      if (method == 'flags' && result is int) flags.value = result;
    } on MissingPluginException {
      // Flutter widget tests can run without the Android host.
    } on PlatformException catch (error) {
      debugPrint('Audio unavailable: ${error.code}');
    }
  }

  static Future<void> load() => _call('flags');
  static void state(String name) => unawaited(_call('state', name));
  static void effect(String name) {
    if ((flags.value & 2) != 0) unawaited(_call('play', name));
  }

  static void toggle(int mask) {
    flags.value ^= mask;
    unawaited(
      _call(mask == 1 ? 'music' : 'effects', (flags.value & mask) != 0),
    );
  }
}

class SoundControls extends StatelessWidget {
  const SoundControls({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: RushSound.flags,
    builder: (context, bits, _) => Wrap(
      alignment: WrapAlignment.center,
      children: [
        for (final mask in [1, 2])
          TextButton.icon(
            onPressed: () => RushSound.toggle(mask),
            icon: Icon(
              mask == 1
                  ? ((bits & mask) != 0 ? Icons.music_note : Icons.music_off)
                  : ((bits & mask) != 0 ? Icons.volume_up : Icons.volume_off),
              size: 18,
            ),
            style: TextButton.styleFrom(
              foregroundColor: Color(
                (bits & mask) != 0 ? 0xff39ddba : 0xffc2d4eb,
              ),
            ),
            label: Text(
              '${mask == 1 ? "موسیقی" : "افکت"} ${(bits & mask) != 0 ? "روشن" : "خاموش"}',
              style: const TextStyle(fontSize: 12),
            ),
          ),
      ],
    ),
  );
}
