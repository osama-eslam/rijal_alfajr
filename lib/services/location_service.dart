import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../core/utils/geo.dart';
import '../data/models/settings.dart';

enum LocationResult { ok, serviceOff, denied, deniedForever, error }

/// GPS access. Positions are used on-device only and never sent anywhere.
class LocationService {
  LocationService._();

  static Future<(LocationResult, Position?)> current() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return (LocationResult.serviceOff, null);
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.deniedForever) return (LocationResult.deniedForever, null);
      if (perm == LocationPermission.denied) return (LocationResult.denied, null);
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 20)),
      );
      return (LocationResult.ok, pos);
    } catch (e) {
      debugPrint('location error: $e');
      return (LocationResult.error, null);
    }
  }

  /// GPS -> SavedPlace with a best-effort city name (geocoding may need network; falls back to coords).
  static Future<(LocationResult, SavedPlace?)> currentPlace(String locale) async {
    final (r, pos) = await current();
    if (pos == null) return (r, null);
    var name = '${pos.latitude.toStringAsFixed(3)}, ${pos.longitude.toStringAsFixed(3)}';
    try {
      final marks = await Geocoding(locale: Locale(locale)).placemarkFromCoordinates(pos.latitude, pos.longitude);
      if (marks.isNotEmpty) {
        final m = marks.first;
        final parts = [m.locality, m.administrativeArea].where((e) => e != null && e.isNotEmpty).toSet();
        if (parts.isNotEmpty) name = parts.join('، ');
      }
    } catch (_) {}
    return (r, SavedPlace(lat: pos.latitude, lng: pos.longitude, name: name, fromGps: true));
  }

  /// Proximity check for mosque check-in. Returns distance in meters or null if unavailable.
  static Future<double?> distanceTo(SavedPlace target) async {
    final (_, pos) = await current();
    if (pos == null) return null;
    return Geo.distanceMeters(pos.latitude, pos.longitude, target.lat, target.lng);
  }
}
