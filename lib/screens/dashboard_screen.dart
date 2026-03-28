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
      context.read<RestaurantProvider>().initializeLocation();
      context.read<FavoritesProvider>().loadFavorites();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<RestaurantProvider, FavoritesProvider>(
      builder: (context, restaurantProvider, favoritesProvider, child) {
        final nearbyRestaurants = restaurantProvider.restaurants.length;
        final favoritesCount = favoritesProvider.favorites.length;
        final openNow = restaurantProvider.restaurants
            .where((r) => r.isOpen == true)
            .length;

        return Scaffold(
          appBar: AppBar(
            title: Text('SaLi Resto'),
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
                    buildDashboardCard('Nearby', nearbyRestaurants, Colors.orange),
                    buildDashboardCard('Favorites', favoritesCount, Colors.red),
                    buildDashboardCard('Open Now', openNow, Colors.green),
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
                        'Nearby Restaurants',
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
                              return buildRestaurantTile(
                                restaurant.name,
                                restaurant.cuisine ?? 'Restaurant',
                                restaurant.rating ?? 4.0,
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
  Widget buildRestaurantTile(String name, String type, double rating) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: Icon(Icons.restaurant, color: Colors.orange),
        title: Text(name),
        subtitle: Text(type),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.star, color: Colors.yellow[700]),
            Text(rating.toStringAsFixed(1)),
          ],
        ),
        onTap: () {
          Navigator.pushNamed(context, '/map');
        },
      ),
    );
  }
}