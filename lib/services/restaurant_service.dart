import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import '../config/api_config.dart';

class Restaurant {
  final String name;
  final double lat;
  final double lng;
  final double? distanceKm;

  Restaurant({
    required this.name,
    required this.lat,
    required this.lng,
    this.distanceKm,
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    return Restaurant(
      name: json['name'] ?? '',
      lat: (json['lat'] ?? 0.0).toDouble(),
      lng: (json['lng'] ?? 0.0).toDouble(),
      distanceKm: json['distance_km']?.toDouble(),
    );
  }
}

class RestaurantService {
  static String get baseUrl => ApiConfig.baseUrl;

  static Future<List<Restaurant>> getNearbyRestaurants() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception(
          'Location services are disabled. Please enable location services.',
        );
      }

      // Check location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception(
            'Location permission denied. Please enable location access.',
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception(
          'Location permission permanently denied. Please enable in settings.',
        );
      }

      // Get user location
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final response = await http.post(
        Uri.parse('$baseUrl/nearby'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'lat': position.latitude, 'lng': position.longitude}),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Restaurant.fromJson(json)).toList();
      } else {
        throw Exception(
          'Failed to load nearby restaurants: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error getting nearby restaurants: $e');
    }
  }

  static Future<Map<String, List<Restaurant>>> getAllRestaurants() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/all'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return {
          'top_5': (data['top_5'] as List)
              .map((json) => Restaurant.fromJson(json))
              .toList(),
          'all': (data['all'] as List)
              .map((json) => Restaurant.fromJson(json))
              .toList(),
        };
      } else {
        throw Exception('Failed to load restaurants: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error getting restaurants: $e');
    }
  }
}
