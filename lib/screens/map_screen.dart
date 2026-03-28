import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/restaurant_provider.dart';
import '../providers/favorites_provider.dart';
import '../widgets/filter_dialog.dart';

class MapScreen extends StatefulWidget {
  @override
  _MapScreenState createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<RestaurantProvider>();
      if (provider.userLocation == null) {
        provider.initializeLocation();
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
                          subdomains: ['a', 'b', 'c'],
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
                              point: LatLng(restaurant.lat, restaurant.lon),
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

                    /// 🔍 SEARCH BAR
                    Positioned(
                      top: 50,
                      left: 16,
                      right: 16,
                      child: _buildSearchBar(),
                    ),

                    /// 🎯 FILTER BUTTON
                    Positioned(
                      top: 110,
                      right: 16,
                      child: FloatingActionButton(
                        mini: true,
                        onPressed: _openFilterDialog,
                        child: Icon(Icons.filter_list),
                      ),
                    ),

                    /// 📍 RECENTER BUTTON
                    Positioned(
                      bottom: 100,
                      right: 16,
                      child: FloatingActionButton(
                        onPressed: _recenterMap,
                        child: Icon(Icons.my_location),
                      ),
                    ),

                    /// ⭐ FAVORITES BUTTON
                    Positioned(
                      bottom: 30,
                      right: 16,
                      child: FloatingActionButton(
                        onPressed: () => Navigator.pushNamed(context, '/favorites'),
                        child: Icon(Icons.star),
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
                    context.read<RestaurantProvider>().fetchNearbyRestaurants();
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
          setState(() {});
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
          height: 300,
          child: Column(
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
              if (restaurant.cuisine != null)
                Text("Cuisine: ${restaurant.cuisine}"),
              if (restaurant.address != null)
                Text("Address: ${restaurant.address}"),
              if (restaurant.rating != null)
                Text("Rating: ⭐ ${restaurant.rating}"),
              if (restaurant.isOpen != null)
                Text(
                  restaurant.isOpen! ? "Open Now" : "Closed",
                  style: TextStyle(
                    color: restaurant.isOpen! ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              SizedBox(height: 16),

              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _openExternalMap(
                      restaurant.lat,
                      restaurant.lon,
                    ),
                    icon: Icon(Icons.navigation),
                    label: Text("Navigate"),
                  ),
                  SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close),
                    label: Text("Close"),
                  ),
                ],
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