import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/favorites_provider.dart';
import '../providers/restaurant_provider.dart';

class FavoritesScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Favorites'),
        actions: [
          Consumer<FavoritesProvider>(
            builder: (context, provider, child) {
              if (provider.favorites.isNotEmpty) {
                return IconButton(
                  icon: Icon(Icons.clear_all),
                  onPressed: () => _showClearDialog(context, provider),
                );
              }
              return SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer<FavoritesProvider>(
        builder: (context, provider, child) {
          if (provider.favorites.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No favorites yet',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Add restaurants to your favorites from the map',
                    style: TextStyle(color: Colors.grey),
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pushNamed(context, '/map'),
                    child: Text('Explore Restaurants'),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: provider.favorites.length,
            itemBuilder: (context, index) {
              final restaurant = provider.favorites[index];
              return Card(
                margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.orange,
                    child: Icon(
                      Icons.restaurant,
                      color: Colors.white,
                    ),
                  ),
                  title: Text(
                    restaurant.name,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (restaurant.cuisine != null)
                        Text(restaurant.cuisine!),
                      if (restaurant.address != null)
                        Text(
                          restaurant.address!,
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      if (restaurant.rating != null)
                        Row(
                          children: [
                            Icon(Icons.star, color: Colors.yellow[700], size: 16),
                            Text(' ${restaurant.rating}'),
                          ],
                        ),
                    ],
                  ),
                  trailing: PopupMenuButton(
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'navigate',
                        child: Row(
                          children: [
                            Icon(Icons.navigation),
                            SizedBox(width: 8),
                            Text('Navigate'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'view_on_map',
                        child: Row(
                          children: [
                            Icon(Icons.map),
                            SizedBox(width: 8),
                            Text('View on Map'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'remove',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Remove', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                    onSelected: (value) {
                      switch (value) {
                        case 'navigate':
                          _openExternalMap(restaurant.lat, restaurant.lon);
                          break;
                        case 'view_on_map':
                          context.read<RestaurantProvider>().setSelectedRestaurant(restaurant);
                          Navigator.pushNamed(context, '/map');
                          break;
                        case 'remove':
                          provider.removeFromFavorites(restaurant.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${restaurant.name} removed from favorites'),
                              action: SnackBarAction(
                                label: 'Undo',
                                onPressed: () => provider.addToFavorites(restaurant),
                              ),
                            ),
                          );
                          break;
                      }
                    },
                  ),
                  onTap: () {
                    context.read<RestaurantProvider>().setSelectedRestaurant(restaurant);
                    Navigator.pushNamed(context, '/map');
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showClearDialog(BuildContext context, FavoritesProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Clear All Favorites'),
        content: Text('Are you sure you want to remove all favorites?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              provider.clearFavorites();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('All favorites cleared')),
              );
            },
            child: Text('Clear All', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _openExternalMap(double lat, double lon) async {
    final url = 'https://www.google.com/maps/search/?api=1&query=$lat,$lon';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }
}