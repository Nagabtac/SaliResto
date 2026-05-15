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
  String _searchQuery = '';
  String _categoryFilter = 'All';
  String _municipalityFilter = 'All';

  List<Restaurant> get restaurants => _filteredRestaurants;
  LatLng? get userLocation => _userLocation;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Restaurant? get selectedRestaurant => _selectedRestaurant;
  String get searchQuery => _searchQuery;
  String get categoryFilter => _categoryFilter;
  String get municipalityFilter => _municipalityFilter;

  // La Union center coordinates (San Juan area)
  static const LatLng laUnionCenter = LatLng(16.6765, 120.3412);

  Future<void> initialize() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Try to get actual device location first
      try {
        print('Attempting to get device GPS location...');
        _userLocation = await LocationService.getCurrentLocation();
        print('GPS location obtained: ${_userLocation!.latitude}, ${_userLocation!.longitude}');
      } catch (e) {
        // If GPS fails, try last known location
        print('GPS failed, trying last known location: $e');
        _userLocation = await LocationService.getLastKnownLocation();
        
        // If still no location, use La Union center as fallback
        if (_userLocation == null) {
          print('No location available, using La Union center');
          _userLocation = laUnionCenter;
        }
      }

      // Load all restaurants from OSM for La Union
      await loadRestaurants();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadRestaurants() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _restaurants = await _osmService.fetchLaUnionRestaurants();
      await applyFilters();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchRestaurants(String query) async {
    _searchQuery = query;
    // Just apply filters with the search query - no API call needed
    // The applyFilters method already does partial matching with contains()
    await applyFilters();
  }

  Future<void> applyFilters() async {
    _filteredRestaurants = _restaurants.where((restaurant) {
      // Text search with partial matching
      if (_searchQuery.isNotEmpty) {
        final searchLower = _searchQuery.toLowerCase();
        final nameLower = restaurant.name.toLowerCase();
        final typeLower = restaurant.type?.toLowerCase() ?? '';
        final municipalityLower = restaurant.municipality?.toLowerCase() ?? '';
        final cuisineLower = restaurant.cuisine?.toLowerCase() ?? '';
        
        // Check if search query matches any part of the restaurant data
        final matchesName = nameLower.contains(searchLower);
        final matchesType = typeLower.contains(searchLower);
        final matchesMunicipality = municipalityLower.contains(searchLower);
        final matchesCuisine = cuisineLower.contains(searchLower);
        
        // Also check if any word in the name starts with the search query
        final nameWords = nameLower.split(' ');
        final matchesWordStart = nameWords.any((word) => word.startsWith(searchLower));
        
        if (!matchesName && !matchesType && !matchesMunicipality && !matchesCuisine && !matchesWordStart) {
          return false;
        }
      }

      // Category filter
      if (_categoryFilter != 'All') {
        if (restaurant.category != _categoryFilter) {
          return false;
        }
      }

      // Municipality filter
      if (_municipalityFilter != 'All') {
        if (restaurant.municipality != _municipalityFilter) {
          return false;
        }
      }

      return true;
    }).toList();

    // Sort by relevance when searching
    if (_searchQuery.isNotEmpty) {
      final searchLower = _searchQuery.toLowerCase();
      _filteredRestaurants.sort((a, b) {
        final aName = a.name.toLowerCase();
        final bName = b.name.toLowerCase();
        
        // Prioritize exact starts
        final aStartsWith = aName.startsWith(searchLower);
        final bStartsWith = bName.startsWith(searchLower);
        
        if (aStartsWith && !bStartsWith) return -1;
        if (!aStartsWith && bStartsWith) return 1;
        
        // Then prioritize word starts
        final aWords = aName.split(' ');
        final bWords = bName.split(' ');
        final aWordStarts = aWords.any((word) => word.startsWith(searchLower));
        final bWordStarts = bWords.any((word) => word.startsWith(searchLower));
        
        if (aWordStarts && !bWordStarts) return -1;
        if (!aWordStarts && bWordStarts) return 1;
        
        // Finally sort alphabetically
        return aName.compareTo(bName);
      });
    } else {
      // Sort by distance if user location is available and not searching
      if (_userLocation != null) {
        _filteredRestaurants.sort((a, b) {
          final distanceA = LocationService.calculateDistance(
            _userLocation!,
            LatLng(a.latitude, a.longitude),
          );
          final distanceB = LocationService.calculateDistance(
            _userLocation!,
            LatLng(b.latitude, b.longitude),
          );
          return distanceA.compareTo(distanceB);
        });
      }
    }

    notifyListeners();
  }

  void setSelectedRestaurant(Restaurant? restaurant) {
    _selectedRestaurant = restaurant;
    notifyListeners();
  }

  Future<void> setCategoryFilter(String category) async {
    _categoryFilter = category;
    await applyFilters();
  }

  Future<void> setMunicipalityFilter(String municipality) async {
    _municipalityFilter = municipality;
    await applyFilters();
  }

  Future<void> clearFilters() async {
    _searchQuery = '';
    _categoryFilter = 'All';
    _municipalityFilter = 'All';
    await applyFilters();
  }

  Future<List<String>> getCategories() async {
    return [
      'All',
      'Cafe',
      'Restaurant',
      'Carinderia',
      'Seafood',
      'Filipino',
      'Greek',
      'Thai',
      'Mexican',
      'Bakery',
      'Food Park',
    ];
  }

  Future<List<String>> getMunicipalities() async {
    final municipalities = _restaurants
        .map((r) => r.municipality ?? 'La Union')
        .toSet()
        .toList()
      ..sort();
    return ['All', ...municipalities];
  }

  double? getDistanceToRestaurant(Restaurant restaurant) {
    if (_userLocation == null) return null;
    return LocationService.calculateDistance(
      _userLocation!,
      LatLng(restaurant.latitude, restaurant.longitude),
    );
  }
}