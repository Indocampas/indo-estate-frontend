import 'package:latlong2/latlong.dart';

class MapConfig {
  MapConfig._();

  static const String apiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
    defaultValue: 'AIzaSyDsEaKCWqIqspwSAd5YqTDqe7x8THn9vvQ',
  );

  static bool get hasKey => apiKey.isNotEmpty && !apiKey.startsWith('PASTE');

  static const LatLng fallbackCenter = LatLng(11.1271, 78.6569);
}
