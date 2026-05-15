import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/restaurant_provider.dart';
import '../providers/favorites_provider.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RestaurantProvider>().initialize();
      context.read<FavoritesProvider>().loadFavorites();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<RestaurantProvider, FavoritesProvider>(
      builder: (context, restaurantProvider, favoritesProvider, child) {
        final nearbyRestaurants = restaurantProvider.restaurants.length;
        final favoritesCount = favoritesProvider.favorites.length;

        return Scaffold(
          appBar: AppBar(
            title: Text('SaLi Resto - La Union'),
            elevation: 0,
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                /// Summary Cards
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    buildDashboardCard('Total', nearbyRestaurants, Colors.orange),
                    buildDashboardCard('Favorites', favoritesCount, Colors.red),
                    buildDashboardCard('La Union', nearbyRestaurants, Colors.green),
                  ],
                ),

                SizedBox(height: 20),

                /// Quick Action Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    buildActionButton(
                      icon: Icons.map,
                      label: 'Map',
                      onTap: () {
                        Navigator.pushNamed(context, '/map');
                      },
                    ),
                    buildActionButton(
                      icon: Icons.favorite,
                      label: 'Favorites',
                      onTap: () {
                        Navigator.pushNamed(context, '/favorites');
                      },
                    ),
                    buildActionButton(
                      icon: Icons.search,
                      label: 'Search',
                      onTap: () {
                        Navigator.pushNamed(context, '/map');
                      },
                    ),
                    buildActionButton(
                      icon: Icons.filter_list,
                      label: 'Filters',
                      onTap: () {
                        Navigator.pushNamed(context, '/map');
                      },
                    ),
                  ],
                ),

                SizedBox(height: 30),

                /// Trending Restaurants / Suggestions
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'La Union Restaurants',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 10),
                      if (restaurantProvider.isLoading)
                        Center(child: CircularProgressIndicator())
                      else if (restaurantProvider.error != null)
                        Center(child: Text('Error: ${restaurantProvider.error}'))
                      else
                        Expanded(
                          child: ListView.builder(
                            itemCount: restaurantProvider.restaurants.take(5).length,
                            itemBuilder: (context, index) {
                              final restaurant = restaurantProvider.restaurants[index];
                              final distance = restaurantProvider.getDistanceToRestaurant(restaurant);
                              return buildRestaurantTile(
                                restaurant.name,
                                restaurant.type ?? 'Restaurant',
                                restaurant.municipality ?? 'La Union',
                                distance,
                                index,
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Dashboard Card Widget
  Widget buildDashboardCard(String title, int count, Color color) {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('$count',
              style: TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold, color: color)),
          SizedBox(height: 5),
          Text(title, style: TextStyle(color: color)),
        ],
      ),
    );
  }

  /// Quick Action Button
  Widget buildActionButton(
      {required IconData icon, required String label, required Function() onTap}) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: CircleAvatar(
            radius: 28,
            backgroundColor: Colors.blueAccent,
            child: Icon(icon, color: Colors.white, size: 28),
          ),
        ),
        SizedBox(height: 5),
        Text(label),
      ],
    );
  }

  /// Restaurant Tile
  Widget buildRestaurantTile(String name, String type, String municipality, double? distance, int index) {
    return Consumer<RestaurantProvider>(
      builder: (context, provider, child) {
        final restaurant = provider.restaurants[index];
        return Card(
          margin: EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            leading: Icon(Icons.restaurant, color: Colors.orange),
            title: Text(name),
            subtitle: Text('$type • $municipality'),
            trailing: distance != null
                ? Text('${(distance / 1000).toStringAsFixed(1)} km')
                : null,
            onTap: () {
              // Select the restaurant
              provider.setSelectedRestaurant(restaurant);
              // Navigate to map
              Navigator.pushNamed(context, '/map');
            },
          ),
        );
      },
    );
  }
}