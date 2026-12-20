import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:sharif_rush/game/run.dart';
import 'package:sharif_rush/game/vista.dart';

void main() {
  testWidgets('all scenery, item and character variants render', (
    tester,
  ) async {
    for (final size in [
      const Size(320, 568),
      const Size(390, 800),
      const Size(640, 960),
    ]) {
      final recorder = PictureRecorder();
      final canvas = Canvas(recorder);
      final a = Art(canvas);
      for (final distance in [0.0, 12.0, 241.0, 500.0]) {
        a.campus(size.width, size.height, distance);
      }
      for (final k in Kind.values) {
        a.item(k);
      }
      for (int i = 0; i < 6; i++) {
        a.person(i, .3);
        a.person(i, .2, jumping: true);
        a.person(i, .7, sliding: true);
      }
      RushBanner(1, 4).paint(canvas, const Size(280, 140));
      final picture = recorder.endRecording();
      expect(picture.approximateBytesUsed, greaterThan(0));
      picture.dispose();
    }
  });
}
