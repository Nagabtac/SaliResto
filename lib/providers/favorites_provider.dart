import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/restaurant.dart';

class FavoritesProvider with ChangeNotifier {
  List<Restaurant> _favorites = [];
  
  List<Restaurant> get favorites => _favorites;
  
  bool isFavorite(String restaurantId) {
    return _favorites.any((restaurant) => restaurant.id == restaurantId);
  }

  Future<void> loadFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final favoritesJson = prefs.getStringList('favorites') ?? [];
      
      _favorites = favoritesJson
          .map((json) => Restaurant.fromJson(jsonDecode(json)))
          .toList();
      
      notifyListeners();
    } catch (e) {
      print('Error loading favorites: $e');
    }
  }

  Future<void> addToFavorites(Restaurant restaurant) async {
    if (!isFavorite(restaurant.id)) {
      _favorites.add(restaurant);
      await _saveFavorites();
      notifyListeners();
    }
  }

  Future<void> removeFromFavorites(String restaurantId) async {
    _favorites.removeWhere((restaurant) => restaurant.id == restaurantId);
    await _saveFavorites();
    notifyListeners();
  }

  Future<void> toggleFavorite(Restaurant restaurant) async {
    if (isFavorite(restaurant.id)) {
      await removeFromFavorites(restaurant.id);
    } else {
      await addToFavorites(restaurant);
    }
  }

  Future<void> _saveFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final favoritesJson = _favorites
          .map((restaurant) => jsonEncode(restaurant.toJson()))
          .toList();
      
      await prefs.setStringList('favorites', favoritesJson);
    } catch (e) {
      print('Error saving favorites: $e');
    }
  }

  Future<void> clearFavorites() async {
    _favorites.clear();
    await _saveFavorites();
    notifyListeners();
  }
}