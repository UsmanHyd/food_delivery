import 'dart:convert';
import 'package:http/http.dart' as http;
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

class RestaurantServiceFallback {
  static String get baseUrl => ApiConfig.baseUrl;

  // Fallback method that doesn't require location
  static Future<List<Restaurant>> getNearbyRestaurants() async {
    try {
      // Just return the first 5 restaurants as "nearby"
      final allData = await getAllRestaurants();
      return (allData['all'] ?? []).take(5).toList();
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
