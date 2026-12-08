import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class LocationResult {
  final String district;
  final String city;
  final String country;
  final double latitude;
  final double longitude;
  final String recommendedRegion;

  const LocationResult({
    required this.district,
    required this.city,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.recommendedRegion,
  });

  String get displayLabel {
    final parts = [district, city, country]
        .where((s) => s.isNotEmpty && s != '-')
        .toList();
    return parts.isEmpty ? 'Lokasi Terdeteksi' : parts.join(', ');
  }

  String get coordinatesText =>
      '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';
}

/// Service GPS dan reverse geocoding untuk menentukan wilayah & rekomendasi server game.
class LocationService {
  Future<LocationResult> detectLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Layanan lokasi (GPS) belum aktif. Mohon aktifkan GPS.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Izin akses lokasi ditolak oleh pengguna.');
      }
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Izin lokasi ditolak permanen. Silakan aktifkan di Pengaturan aplikasi.',
      );
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 15),
      ),
    );

    String district = '-';
    String city = '-';
    String country = '-';

    if (GeocodingPlatformFactory.instance != null) {
      try {
        final geocoding = Geocoding();
        final placemarks = await geocoding
            .placemarkFromCoordinates(position.latitude, position.longitude)
            .timeout(const Duration(seconds: 12));
        if (placemarks.isNotEmpty) {
          final place = placemarks.first;
          district = _firstNonEmpty([place.subLocality, place.locality]);
          city = _firstNonEmpty(
            [place.subAdministrativeArea, place.administrativeArea],
          );
          country = _firstNonEmpty([place.country, place.isoCountryCode]);
        }
      } catch (_) {
        // Tetap kembalikan koordinat meski reverse geocoding gagal/offline.
      }
    }

    final region = _recommendServerRegion(
      position.latitude,
      position.longitude,
      country,
    );

    return LocationResult(
      district: district,
      city: city,
      country: country,
      latitude: position.latitude,
      longitude: position.longitude,
      recommendedRegion: region,
    );
  }

  static String _firstNonEmpty(List<String?> candidates) {
    for (final c in candidates) {
      if (c != null && c.trim().isNotEmpty) {
        return c.trim();
      }
    }
    return '-';
  }

  static String _recommendServerRegion(
    double lat,
    double lng,
    String country,
  ) {
    final lower = country.toLowerCase();
    if (lower.contains('indonesia') ||
        lower.contains('singapore') ||
        lower.contains('malaysia') ||
        (lat >= -12 && lat <= 25 && lng >= 90 && lng <= 145)) {
      return 'Asia Tenggara (SEA / Singapore)';
    }
    if (lng > 60 && lat > 20) {
      return 'Asia Timur (Tokyo / Hong Kong)';
    }
    if (lng >= -25 && lng <= 60) {
      return 'Eropa (Frankfurt / London)';
    }
    return 'Amerika (NA / US-West)';
  }
}
