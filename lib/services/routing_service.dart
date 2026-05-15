import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class RoutingService {
  // Using OSRM public API - No API key needed, no CORS issues
  static const String _baseUrl = 'https://router.project-osrm.org/route/v1/driving';

  /// Get route from start to end following roads
  Future<List<LatLng>> getRoute(LatLng start, LatLng end) async {
    try {
      // OSRM format with additional parameters for better accuracy
      final url = Uri.parse(
        '$_baseUrl/${start.longitude},${start.latitude};${end.longitude},${end.latitude}'
        '?overview=full'
        '&geometries=geojson'
        '&steps=true'
        '&annotations=true'
        '&continue_straight=false'
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data['code'] == 'Ok' && data['routes'] != null && data['routes'].isNotEmpty) {
          final coordinates = data['routes'][0]['geometry']['coordinates'] as List;
          
          // Convert coordinates to LatLng with higher precision
          return coordinates.map((coord) {
            return LatLng(
              (coord[1] as num).toDouble(), 
              (coord[0] as num).toDouble()
            );
          }).toList();
        }
      }
      
      print('Routing API error: ${response.statusCode}');
      // Fallback to straight line
      return [start, end];
    } catch (e) {
      print('Error getting route: $e');
      // Fallback to straight line
      return [start, end];
    }
  }

  /// Get route with additional information (distance, duration)
  Future<Map<String, dynamic>> getRouteWithInfo(LatLng start, LatLng end) async {
    try {
      // OSRM format with additional parameters for better accuracy
      final url = Uri.parse(
        '$_baseUrl/${start.longitude},${start.latitude};${end.longitude},${end.latitude}'
        '?overview=full'
        '&geometries=geojson'
        '&steps=true'
        '&annotations=true'
        '&continue_straight=false'
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data['code'] == 'Ok' && data['routes'] != null && data['routes'].isNotEmpty) {
          final route = data['routes'][0];
          final coordinates = route['geometry']['coordinates'] as List;
          
          // Convert coordinates to LatLng with higher precision
          final routePoints = coordinates.map((coord) {
            return LatLng(
              (coord[1] as num).toDouble(), 
              (coord[0] as num).toDouble()
            );
          }).toList();

          // Get distance and duration
          final distance = (route['distance'] as num).toDouble();
          final duration = (route['duration'] as num).toDouble();

          return {
            'route': routePoints,
            'distance': distance, // in meters
            'duration': duration, // in seconds
          };
        }
      }
      
      print('Routing API error: ${response.statusCode}');
      // Fallback to straight line
      return {
        'route': [start, end],
        'distance': 0,
        'duration': 0,
      };
    } catch (e) {
      print('Error getting route: $e');
      // Fallback to straight line
      return {
        'route': [start, end],
        'distance': 0,
        'duration': 0,
      };
    }
  }
}
