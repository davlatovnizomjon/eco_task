import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import 'package:eco_task/infrastructure/dto/models/chat_message.dart';

/// Finds where the phone is now, for sharing a place in a chat. Throws a [PlaceUnavailable] when the person refuses the
/// permission or the location service is off.
abstract final class PlaceFinder {
  /// Current position with a readable address line (empty when the address cannot be found).
  static Future<ChatLocation> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) throw const PlaceUnavailable();
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      throw const PlaceUnavailable();
    }
    final here = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
    var place = '';
    try {
      final found = await Geocoding().placemarkFromCoordinates(here.latitude, here.longitude);
      if (found.isNotEmpty) {
        final p = found.first;
        place = [
          p.subAdministrativeArea,
          p.street,
        ].whereType<String>().where((part) => part.trim().isNotEmpty).toSet().join(', ');
      }
    } catch (_) {
      // No address: the coordinates alone are still a useful place.
    }
    return ChatLocation(
      latitude: double.parse(here.latitude.toStringAsFixed(6)),
      longitude: double.parse(here.longitude.toStringAsFixed(6)),
      place: place,
    );
  }
}

/// The phone's position could not be read (permission refused or the location service is off).
class PlaceUnavailable implements Exception {
  /// Builds the failure.
  const PlaceUnavailable();
}
