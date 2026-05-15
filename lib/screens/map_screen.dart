import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/restaurant_provider.dart';
import '../providers/favorites_provider.dart';
import '../widgets/filter_dialog.dart';
import '../services/routing_service.dart';
import 'restaurant_details_screen.dart';

class MapScreen extends StatefulWidget {
  @override
  _MapScreenState createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  final RoutingService _routingService = RoutingService();
  
  LatLng? _navigationDestination;
  List<LatLng> _routePoints = [];
  bool _isLoadingRoute = false;
  double? _routeDistance;
  double? _routeDuration;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<RestaurantProvider>();
      if (provider.restaurants.isEmpty) {
        provider.initialize();
      }
      
      // If a restaurant is selected, center on it and show details
      if (provider.selectedRestaurant != null) {
        final restaurant = provider.selectedRestaurant!;
        _mapController.move(
          LatLng(restaurant.latitude, restaurant.longitude),
          16,
        );
        
        // Show restaurant details after a short delay
        Future.delayed(Duration(milliseconds: 500), () {
          if (mounted) {
            _onMarkerTap(restaurant);
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<RestaurantProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          body: provider.userLocation == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Getting your location...'),
                      if (provider.error != null) ...[
                        SizedBox(height: 8),
                        Text(
                          'Error: ${provider.error}',
                          style: TextStyle(color: Colors.red),
                        ),
                      ],
                    ],
                  ),
                )
              : Stack(
                  children: [
                    /// 🗺️ MAP
                    FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: provider.userLocation!,
                        initialZoom: 15,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                          subdomains: const ['a', 'b', 'c'],
                          userAgentPackageName: 'com.example.sali_resto_app',
                        ),

                        /// 🔵 NAVIGATION ROUTE LINE
                        if (_routePoints.isNotEmpty)
                          PolylineLayer(
                            polylines: [
                              Polyline(
                                points: _routePoints,
                                color: Colors.blue,
                                strokeWidth: 4.0,
                              ),
                            ],
                          ),

                        /// User Location Marker
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: provider.userLocation!,
                              child: Icon(
                                Icons.my_location,
                                color: Colors.blue,
                                size: 30,
                              ),
                            ),
                          ],
                        ),

                        /// 📍 RESTAURANT MARKERS
                        MarkerLayer(
                          markers: provider.restaurants.map((restaurant) {
                            return Marker(
                              point: LatLng(restaurant.latitude, restaurant.longitude),
                              child: GestureDetector(
                                onTap: () => _onMarkerTap(restaurant),
                                child: Icon(
                                  Icons.location_on,
                                  color: provider.selectedRestaurant?.id == restaurant.id
                                      ? Colors.red
                                      : Colors.orange,
                                  size: 35,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),

                    /// 🏠 LOGO / HOME BUTTON
                    Positioned(
                      top: 16,
                      left: 16,
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(context, '/dashboard');
                        },
                        child: Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.restaurant_menu,
                                color: Colors.orange,
                                size: 24,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'SaLi',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    /// 🔍 SEARCH BAR
                    Positioned(
                      top: 76,
                      left: 16,
                      right: 16,
                      child: _buildSearchBar(),
                    ),

                    /// 🎯 FILTER BUTTON
                    Positioned(
                      top: 136,
                      right: 16,
                      child: FloatingActionButton(
                        mini: true,
                        heroTag: 'filter_button',
                        onPressed: _openFilterDialog,
                        child: Icon(Icons.filter_list),
                      ),
                    ),

                    /// 📍 RECENTER BUTTON
                    Positioned(
                      bottom: 100,
                      right: 16,
                      child: FloatingActionButton(
                        heroTag: 'recenter_button',
                        onPressed: _recenterMap,
                        child: Icon(Icons.my_location),
                      ),
                    ),

                    /// ⭐ FAVORITES BUTTON
                    Positioned(
                      bottom: 30,
                      right: 16,
                      child: FloatingActionButton(
                        heroTag: 'favorites_button',
                        onPressed: () => Navigator.pushNamed(context, '/favorites'),
                        child: Icon(Icons.star),
                      ),
                    ),

                    /// 🛑 STOP NAVIGATION BUTTON
                    if (_navigationDestination != null)
                      Positioned(
                        bottom: 170,
                        right: 16,
                        child: FloatingActionButton(
                          heroTag: 'stop_navigation_button',
                          backgroundColor: Colors.red,
                          onPressed: _stopNavigation,
                          child: Icon(Icons.close, color: Colors.white),
                        ),
                      ),

                    /// Loading indicator
                    if (provider.isLoading)
                      Positioned(
                        top: 120,
                        left: 16,
                        child: Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                              SizedBox(width: 8),
                              Text('Loading...'),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
          bottomNavigationBar: _navigationDestination != null
              ? Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade700,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: Offset(0, -2),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Navigating',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                              SizedBox(height: 4),
                              if (_routeDistance != null && _routeDistance! > 0)
                                Row(
                                  children: [
                                    Icon(Icons.straighten, color: Colors.white, size: 16),
                                    SizedBox(width: 4),
                                    Text(
                                      '${(_routeDistance! / 1000).toStringAsFixed(1)} km',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    if (_routeDuration != null && _routeDuration! > 0) ...[
                                      SizedBox(width: 16),
                                      Icon(Icons.access_time, color: Colors.white, size: 16),
                                      SizedBox(width: 4),
                                      Text(
                                        '${(_routeDuration! / 60).round()} min',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: _stopNavigation,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          ),
                          child: Text('Stop'),
                        ),
                      ],
                    ),
                  ),
                )
              : null,
        );
      },
    );
  }

  void _onMarkerTap(restaurant) {
    context.read<RestaurantProvider>().setSelectedRestaurant(restaurant);
    
    showModalBottomSheet(
      context: context,
      builder: (_) => _buildRestaurantDetails(restaurant),
    );
  }

  void _recenterMap() {
    final provider = context.read<RestaurantProvider>();
    if (provider.userLocation != null) {
      _mapController.move(provider.userLocation!, 16);
    }
  }

  /// 🔍 SEARCH UI
  Widget _buildSearchBar() {
    return Material(
      elevation: 5,
      borderRadius: BorderRadius.circular(30),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: "Search restaurants...",
          prefixIcon: Icon(Icons.search),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    context.read<RestaurantProvider>().searchRestaurants('');
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: EdgeInsets.all(15),
        ),
        onSubmitted: (query) {
          context.read<RestaurantProvider>().searchRestaurants(query);
        },
        onChanged: (query) {
          // Trigger search on every keystroke for real-time results
          context.read<RestaurantProvider>().searchRestaurants(query);
          setState(() {}); // Update UI to show/hide clear button
        },
      ),
    );
  }

  /// 📄 DETAILS PANEL
  Widget _buildRestaurantDetails(restaurant) {
    return Consumer<FavoritesProvider>(
      builder: (context, favoritesProvider, child) {
        final isFavorite = favoritesProvider.isFavorite(restaurant.id);
        
        return Container(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      restaurant.name,
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    onPressed: () => favoritesProvider.toggleFavorite(restaurant),
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? Colors.red : null,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Text("Type: ${restaurant.type ?? 'Restaurant'}"),
              Text("Municipality: ${restaurant.municipality ?? 'La Union'}"),
              Text("Category: ${restaurant.category ?? 'Restaurant'}"),
              if (restaurant.cuisine != null)
                Text("Cuisine: ${restaurant.cuisine}"),
              if (restaurant.address != null)
                Text("Address: ${restaurant.address}"),
              SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        _startNavigation(restaurant);
                        Navigator.pop(context);
                      },
                      icon: Icon(Icons.navigation),
                      label: Text("Navigate"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RestaurantDetailsScreen(restaurant: restaurant),
                          ),
                        );
                      },
                      icon: Icon(Icons.star),
                      label: Text("Reviews"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close),
                  label: Text("Close"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openFilterDialog() {
    showModalBottomSheet(
      context: context,
      builder: (_) => FilterDialog(),
    );
  }

  void _startNavigation(restaurant) async {
    final provider = context.read<RestaurantProvider>();
    if (provider.userLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Location not available'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() {
      _isLoadingRoute = true;
      _navigationDestination = LatLng(restaurant.latitude, restaurant.longitude);
    });

    try {
      // Get route from routing service
      final routeInfo = await _routingService.getRouteWithInfo(
        provider.userLocation!,
        _navigationDestination!,
      );

      setState(() {
        _routePoints = routeInfo['route'] as List<LatLng>;
        _routeDistance = routeInfo['distance'] as double?;
        _routeDuration = routeInfo['duration'] as double?;
        _isLoadingRoute = false;
      });

      // Center map to show both points
      _fitBounds(_routePoints);
    } catch (e) {
      setState(() {
        _isLoadingRoute = false;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not calculate route'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _stopNavigation() {
    setState(() {
      _navigationDestination = null;
      _routePoints = [];
      _routeDistance = null;
      _routeDuration = null;
    });
  }

  void _fitBounds(List<LatLng> points) {
    if (points.isEmpty) return;

    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLon = points.first.longitude;
    double maxLon = points.first.longitude;

    for (var point in points) {
      if (point.latitude < minLat) minLat = point.latitude;
      if (point.latitude > maxLat) maxLat = point.latitude;
      if (point.longitude < minLon) minLon = point.longitude;
      if (point.longitude > maxLon) maxLon = point.longitude;
    }

    final center = LatLng(
      (minLat + maxLat) / 2,
      (minLon + maxLon) / 2,
    );

    // Calculate appropriate zoom level
    final latDiff = maxLat - minLat;
    final lonDiff = maxLon - minLon;
    final maxDiff = latDiff > lonDiff ? latDiff : lonDiff;
    
    double zoom = 15;
    if (maxDiff > 0.1) {
      zoom = 11;
    } else if (maxDiff > 0.05) {
      zoom = 12;
    } else if (maxDiff > 0.02) {
      zoom = 13;
    } else if (maxDiff > 0.01) {
      zoom = 14;
    }

    _mapController.move(center, zoom);
  }

  void _openExternalMap(double lat, double lon) async {
    final url = 'https://www.google.com/maps/search/?api=1&query=$lat,$lon';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open maps')),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}