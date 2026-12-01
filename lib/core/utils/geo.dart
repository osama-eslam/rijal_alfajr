import 'dart:math' as math;

/// On-device geo math. Nothing here is stored or sent anywhere.
class Geo {
  Geo._();

  static const double kaabaLat = 21.4225241;
  static const double kaabaLng = 39.8261818;

  static double _rad(double d) => d * math.pi / 180;
  static double _deg(double r) => r * 180 / math.pi;

  /// Haversine distance in meters.
  static double distanceMeters(double lat1, double lng1, double lat2, double lng2) {
    const r = 6371000.0;
    final dLat = _rad(lat2 - lat1);
    final dLng = _rad(lng2 - lng1);
    final a = math.pow(math.sin(dLat / 2), 2) +
        math.cos(_rad(lat1)) * math.cos(_rad(lat2)) * math.pow(math.sin(dLng / 2), 2);
    return 2 * r * math.asin(math.min(1, math.sqrt(a.toDouble())));
  }

  /// Initial great-circle bearing from point 1 to point 2 (0..360, clockwise from north).
  static double bearing(double lat1, double lng1, double lat2, double lng2) {
    final p1 = _rad(lat1), p2 = _rad(lat2), dl = _rad(lng2 - lng1);
    final y = math.sin(dl) * math.cos(p2);
    final x = math.cos(p1) * math.sin(p2) - math.sin(p1) * math.cos(p2) * math.cos(dl);
    return (_deg(math.atan2(y, x)) + 360) % 360;
  }

  static double qibla(double lat, double lng) => bearing(lat, lng, kaabaLat, kaabaLng);
}
