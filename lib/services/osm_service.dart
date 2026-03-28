import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/restaurant.dart';

class OsmService {
  static const String _overpassUrl = 'https://overpass-api.de/api/interpreter';
  
  Future<List<Restaurant>> fetchNearbyRestaurants(
    double lat, 
    double lon, 
    {int radius = 1000}
  ) async {
    try {
      final query = '''
        [out:json][timeout:25];
        (
          node["amenity"="restaurant"](around:$radius,$lat,$lon);
          node["amenity"="cafe"](around:$radius,$lat,$lon);
          node["amenity"="fast_food"](around:$radius,$lat,$lon);
          node["amenity"="bar"](around:$radius,$lat,$lon);
        );
        out;
      ''';

      final response = await http.post(
        Uri.parse(_overpassUrl),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: query,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final elements = data['elements'] as List;
        
        return elements
            .map((element) => Restaurant.fromOsmData(element))
            .where((restaurant) => restaurant.name != 'Unknown Restaurant')
            .toList();
      } else {
        throw Exception('Failed to fetch restaurants: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching restaurants: $e');
      return _getFallbackRestaurants(lat, lon);
    }
  }

  Future<List<Restaurant>> searchRestaurants(
    String query, 
    double lat, 
    double lon,
    {int radius = 2000}
  ) async {
    try {
      final overpassQuery = '''
        [out:json][timeout:25];
        (
          node["amenity"~"restaurant|cafe|fast_food|bar"]["name"~"$query",i](around:$radius,$lat,$lon);
          node["cuisine"~"$query",i](around:$radius,$lat,$lon);
        );
        out;
      ''';

      final response = await http.post(
        Uri.parse(_overpassUrl),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: overpassQuery,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final elements = data['elements'] as List;
        
        return elements
            .map((element) => Restaurant.fromOsmData(element))
            .where((restaurant) => restaurant.name != 'Unknown Restaurant')
            .toList();
      } else {
        throw Exception('Failed to search restaurants: ${response.statusCode}');
      }
    } catch (e) {
      print('Error searching restaurants: $e');
      return [];
    }
  }

  List<Restaurant> _getFallbackRestaurants(double lat, double lon) {
    // Fallback data when API fails
    return [
      Restaurant(
        id: '1',
        name: 'Cafe Latte',
        lat: lat + 0.001,
        lon: lon + 0.001,
        cuisine: 'Cafe',
        rating: 4.5,
        address: 'Sample Address 1',
        isOpen: true,
      ),
      Restaurant(
        id: '2',
        name: 'Samgyupsal House',
        lat: lat - 0.001,
        lon: lon - 0.001,
        cuisine: 'Korean',
        rating: 4.7,
        address: 'Sample Address 2',
        isOpen: true,
      ),
      Restaurant(
        id: '3',
        name: 'Milk Tea Spot',
        lat: lat + 0.002,
        lon: lon - 0.002,
        cuisine: 'Beverage',
        rating: 4.3,
        address: 'Sample Address 3',
        isOpen: false,
      ),
    ];
  }
}