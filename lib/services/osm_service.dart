import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/restaurant.dart';

class OsmService {
  // Use alternative Overpass API servers
  static const List<String> _overpassUrls = [
    'https://overpass.kumi.systems/api/interpreter',
    'https://overpass-api.de/api/interpreter',
    'https://overpass.openstreetmap.ru/api/interpreter',
  ];
  
  int _currentServerIndex = 0;
  
  // La Union bounding box coordinates
  static const double laUnionMinLat = 16.0;
  static const double laUnionMaxLat = 16.9;
  static const double laUnionMinLon = 120.2;
  static const double laUnionMaxLon = 120.5;
  
  // La Union center (San Juan area)
  static const double laUnionCenterLat = 16.6765;
  static const double laUnionCenterLon = 120.3412;

  Future<List<Restaurant>> fetchLaUnionRestaurants() async {
    // Try each server until one works
    for (int i = 0; i < _overpassUrls.length; i++) {
      try {
        final serverUrl = _overpassUrls[(_currentServerIndex + i) % _overpassUrls.length];
        print('Trying Overpass server: $serverUrl');
        
        final query = '''
          [out:json][timeout:30];
          (
            node["amenity"="restaurant"]($laUnionMinLat,$laUnionMinLon,$laUnionMaxLat,$laUnionMaxLon);
            node["amenity"="cafe"]($laUnionMinLat,$laUnionMinLon,$laUnionMaxLat,$laUnionMaxLon);
            node["amenity"="fast_food"]($laUnionMinLat,$laUnionMinLon,$laUnionMaxLat,$laUnionMaxLon);
            node["amenity"="bar"]($laUnionMinLat,$laUnionMinLon,$laUnionMaxLat,$laUnionMaxLon);
            node["amenity"="food_court"]($laUnionMinLat,$laUnionMinLon,$laUnionMaxLat,$laUnionMaxLon);
          );
          out body;
          >;
          out skel qt;
        ''';

        final response = await http.post(
          Uri.parse(serverUrl),
          headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
            'User-Agent': 'SaLiRestoApp/1.0 (Flutter; contact: your-email@example.com)',
          },
          body: query,
        ).timeout(
          Duration(seconds: 45),
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final elements = data['elements'] as List;
          
          // Remember this working server
          _currentServerIndex = (_currentServerIndex + i) % _overpassUrls.length;
          print('Successfully fetched ${elements.length} elements from $serverUrl');
          
          return elements
              .where((element) => element['type'] == 'node')
              .map((element) => Restaurant.fromOsmData(element))
              .where((restaurant) => restaurant.name != 'Unknown Restaurant')
              .toList();
        } else {
          print('Server $serverUrl returned status: ${response.statusCode}');
          continue; // Try next server
        }
      } catch (e) {
        print('Error with server ${_overpassUrls[(_currentServerIndex + i) % _overpassUrls.length]}: $e');
        if (i == _overpassUrls.length - 1) {
          // Last server also failed
          throw Exception('All Overpass servers failed. Please try again later.');
        }
        continue; // Try next server
      }
    }
    
    throw Exception('Failed to fetch restaurants from all servers');
  }

  Future<List<Restaurant>> searchRestaurants(String query) async {
    try {
      final serverUrl = _overpassUrls[_currentServerIndex];
      
      final overpassQuery = '''
        [out:json][timeout:25];
        (
          node["amenity"~"restaurant|cafe|fast_food|bar|food_court"]["name"~"$query",i]($laUnionMinLat,$laUnionMinLon,$laUnionMaxLat,$laUnionMaxLon);
          node["cuisine"~"$query",i]($laUnionMinLat,$laUnionMinLon,$laUnionMaxLat,$laUnionMaxLon);
        );
        out body;
        >;
        out skel qt;
      ''';

      final response = await http.post(
        Uri.parse(serverUrl),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'User-Agent': 'SaLiRestoApp/1.0 (Flutter; contact: your-email@example.com)',
        },
        body: overpassQuery,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final elements = data['elements'] as List;
        
        return elements
            .where((element) => element['type'] == 'node')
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
}
