import 'dart:convert';

class PinnedLocation {
  final String name;
  final String? adminArea;
  final String? country;
  final double latitude;
  final double longitude;

  const PinnedLocation({
    required this.name,
    this.adminArea,
    this.country,
    required this.latitude,
    required this.longitude,
  });

  String get displayName =>
      adminArea != null ? '$name, $adminArea' : name;

  Map<String, dynamic> toJson() => {
        'name': name,
        'adminArea': adminArea,
        'country': country,
        'latitude': latitude,
        'longitude': longitude,
      };

  factory PinnedLocation.fromJson(Map<String, dynamic> j) => PinnedLocation(
        name: j['name'] as String,
        adminArea: j['adminArea'] as String?,
        country: j['country'] as String?,
        latitude: (j['latitude'] as num).toDouble(),
        longitude: (j['longitude'] as num).toDouble(),
      );

  String toJsonString() => jsonEncode(toJson());

  factory PinnedLocation.fromJsonString(String s) =>
      PinnedLocation.fromJson(jsonDecode(s) as Map<String, dynamic>);
}
