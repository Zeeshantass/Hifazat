import 'package:hifazat/data/models/pinned_location.dart';

class GeocodingResult {
  final String name;
  final String? adminArea;
  final String? country;
  final double latitude;
  final double longitude;

  const GeocodingResult({
    required this.name,
    this.adminArea,
    this.country,
    required this.latitude,
    required this.longitude,
  });

  String get displayLine1 => name;

  String get displayLine2 => [?adminArea, ?country].join(', ');

  PinnedLocation toPinnedLocation() => PinnedLocation(
        name: name,
        adminArea: adminArea,
        country: country,
        latitude: latitude,
        longitude: longitude,
      );
}
