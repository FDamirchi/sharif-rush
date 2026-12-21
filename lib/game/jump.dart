/// Heights in the same logical units used by the actor and traffic painters.
/// At the player's feet Road.scale is 1, independent of screen size.
abstract final class Leap {
  static const duration = .72;
  static const peak = 92.0;
  static const itemScale = 1.13;
  static const pixelSize = 3.0;
  static const binRows = 23;
  static const binHeight = binRows * pixelSize * itemScale;
  static double phase(double left) => (1 - left / duration).clamp(0.0, 1.0);
  static double height(double left) {
    final t = phase(left);
    return 4 * t * (1 - t);
  }

  static bool clearsBin(double left) => height(left) * peak >= binHeight;
}
