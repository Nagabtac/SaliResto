import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../models/restaurant.dart';
import '../services/osm_service.dart';
import '../services/location_service.dart';

class RestaurantProvider with ChangeNotifier {
  final OsmService _osmService = OsmService();
  
  List<Restaurant> _restaurants = [];
  List<Restaurant> _filteredRestaurants = [];
  LatLng? _userLocation;
  bool _isLoading = false;
  String? _error;
  Restaurant? _selectedRestaurant;

  // Filters
  double _maxDistance = 2000; // meters (default 2km)
  String? _cuisineFilter;
  bool _openNowOnly = false;

  List<Restaurant> get restaurants => _filteredRestaurants;
  LatLng? get userLocation => _userLocation;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Restaurant? get selectedRestaurant => _selectedRestaurant;
  double get maxDistance => _maxDistance;
  String? get cuisineFilter => _cuisineFilter;
  bool get openNowOnly => _openNowOnly;

  Future<void> initializeLocation() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _userLocation = await LocationService.getCurrentLocation();
      if (_userLocation != null) {
        await fetchNearbyRestaurants();
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchNearbyRestaurants() async {
    if (_userLocation == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _restaurants = await _osmService.fetchNearbyRestaurants(
        _userLocation!.latitude,
        _userLocation!.longitude,
        radius: _maxDistance.toInt(),
      );
      _applyFilters();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchRestaurants(String query) async {
    if (_userLocation == null || query.isEmpty) {
      _filteredRestaurants = _restaurants;
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final searchResults = await _osmService.searchRestaurants(
        query,
        _userLocation!.latitude,
        _userLocation!.longitude,
      );
      
      // Combine search results with existing restaurants
      final allRestaurants = [..._restaurants, ...searchResults];
      final uniqueRestaurants = <String, Restaurant>{};
      
      for (final restaurant in allRestaurants) {
        uniqueRestaurants[restaurant.id] = restaurant;
      }
      
      _restaurants = uniqueRestaurants.values.toList();
      _applyFilters();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSelectedRestaurant(Restaurant? restaurant) {
    _selectedRestaurant = restaurant;
    notifyListeners();
  }

  void setMaxDistance(double distance) {
    _maxDistance = distance;
    _applyFilters();
    notifyListeners();
  }

  void setCuisineFilter(String? cuisine) {
    _cuisineFilter = cuisine;
    _applyFilters();
    notifyListeners();
  }

  void setOpenNowFilter(bool openNow) {
    _openNowOnly = openNow;
    _applyFilters();
    notifyListeners();
  }

  void clearFilters() {
    _maxDistance = 0; // No limit
    _cuisineFilter = null;
    _openNowOnly = false;
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    _filteredRestaurants = _restaurants.where((restaurant) {
      // Distance filter - skip if distance is 0 (no limit)
      if (_maxDistance > 0 && _userLocation != null) {
        final distance = LocationService.calculateDistance(
          _userLocation!,
          LatLng(restaurant.lat, restaurant.lon),
        );
        if (distance > _maxDistance) return false;
      }

      // Cuisine filter
      if (_cuisineFilter != null && _cuisineFilter!.isNotEmpty) {
        if (restaurant.cuisine?.toLowerCase() != _cuisineFilter!.toLowerCase()) {
          return false;
        }
      }

      // Open now filter
      if (_openNowOnly && restaurant.isOpen != true) {
        return false;
      }

      return true;
    }).toList();

    // Sort by distance if user location is available
    if (_userLocation != null) {
      _filteredRestaurants.sort((a, b) {
        final distanceA = LocationService.calculateDistance(
          _userLocation!,
          LatLng(a.lat, a.lon),
        );
        final distanceB = LocationService.calculateDistance(
          _userLocation!,
          LatLng(b.lat, b.lon),
        );
        return distanceA.compareTo(distanceB);
      });
    }
  }

  List<String> get availableCuisines {
    final cuisines = _restaurants
        .map((r) => r.cuisine)
        .where((c) => c != null)
        .cast<String>()
        .toSet()
        .toList();
    cuisines.sort();
    return cuisines;
  }
}