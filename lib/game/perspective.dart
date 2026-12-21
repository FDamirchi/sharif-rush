import 'run.dart';
export 'jump.dart';

/// Road space from the campus (0) to the runner's feet (1).
/// Continue projecting past the player so props exit below the camera.
abstract final class Road {
  static const top = .335, span = .425;
  static const far = .096, near = .254;
  static double depth(double distance) {
    final t = distance / Run.horizon;
    return (1 - t) / (1 + (near / far - 1) * t);
  }

  static double gap(double z) => far + (near - far) * z;
  static double scale(double z) => gap(z) / near;
  static double height(double z) => top + span * z;

  // Anchor the repeated features in metres, drawing far to near.
  static Iterable<(int, double)> rows(double meters, double step) sync* {
    final first = ((meters + Run.horizon) / step).floor();
    for (var i = first; i * step >= meters + Run.behindCamera; i--) {
      yield (i, depth(i * step - meters));
    }
  }
}
