import 'package:flutter_compass/flutter_compass.dart';

import '../core/utils/geo.dart';

class QiblaReading {
  const QiblaReading({required this.heading, required this.qibla, this.accuracy});
  final double heading; // device heading, degrees from north
  final double qibla; // bearing to the Kaaba from north
  final double? accuracy; // degrees (Android) / null

  /// Angle to rotate the needle (degrees, clockwise) relative to the phone top.
  double get relative => (qibla - heading + 360) % 360;
  bool get aligned => relative < 4 || relative > 356;
  bool get lowAccuracy => accuracy != null && (accuracy! < 0 || accuracy! > 25);
}

class QiblaService {
  QiblaService._();

  static Stream<QiblaReading>? stream(double lat, double lng) {
    final events = FlutterCompass.events;
    if (events == null) return null;
    final q = Geo.qibla(lat, lng);
    return events
        .where((e) => e.heading != null)
        .map((e) => QiblaReading(heading: (e.heading! + 360) % 360, qibla: q, accuracy: e.accuracy));
  }
}
