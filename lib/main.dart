import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/dashboard_screen.dart';
import 'screens/map_screen.dart';
import 'screens/favorites_screen.dart';
import 'providers/restaurant_provider.dart';
import 'providers/favorites_provider.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => RestaurantProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
      ],
      child: MaterialApp(
        title: 'SaLi Resto App',
        theme: ThemeData(
          primarySwatch: Colors.orange,
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: DashboardScreen(),
        routes: {
          '/dashboard': (context) => DashboardScreen(),
          '/map': (context) => MapScreen(),
          '/favorites': (context) => FavoritesScreen(),
        },
      ),
    );
  }
}