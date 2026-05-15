# SaLi Resto App - La Union Edition

A Flutter-based restaurant finder app specifically designed for La Union, Philippines. This app uses OpenStreetMap data to discover restaurants, cafes, and food establishments across La Union.

## Features

- 📍 **La Union Focused**: Automatically limited to La Union province boundaries
- 🗺️ **Interactive Map**: View all restaurants on an OpenStreetMap-powered map
- 🔍 **Smart Search**: Search by restaurant name, cuisine, or type
- 🏷️ **Category Filtering**: Filter by Cafe, Restaurant, Seafood, Filipino, Greek, Thai, Mexican, Bakery, and Food Park
- 📍 **Municipality Filter**: Browse restaurants by municipality
- ⭐ **Favorites**: Save your favorite restaurants for quick access
- 📱 **Navigation**: Direct integration with Google Maps for directions
- 🌐 **Real-time Data**: Fetches accurate location data from OpenStreetMap

## Coverage Area

This app covers restaurants in La Union province, Philippines:
- San Juan
- San Fernando
- Bauang
- Bacnotan
- Naguilian
- Rosario
- And other La Union municipalities

**Bounding Box:**
- Latitude: 16.0° to 16.9°
- Longitude: 120.2° to 120.5°

## Categories

The app automatically categorizes restaurants based on OpenStreetMap data:
- Cafe
- Restaurant
- Seafood
- Filipino
- Greek
- Thai
- Mexican
- Bakery
- Food Park

## Technology Stack

- **Framework**: Flutter
- **State Management**: Provider
- **Maps**: flutter_map with OpenStreetMap
- **Data Source**: OpenStreetMap Overpass API
- **Location**: geolocator
- **Storage**: shared_preferences (for favorites)

## Getting Started

### Prerequisites

- Flutter SDK (>=2.17.0)
- Dart SDK
- Android Studio / VS Code
- Android device or emulator
- Internet connection (for map tiles and restaurant data)

### Installation

1. Clone the repository
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Run the app:
   ```bash
   flutter run
   ```

### Permissions

The app requires:
- **Location Permission**: To show your current location and calculate distances
- **Internet Access**: To fetch restaurant data and map tiles

## How It Works

### Data Fetching

The app uses the Overpass API to query OpenStreetMap data within La Union boundaries:

```dart
// Fetches all restaurants, cafes, fast food, bars, and food courts in La Union
[out:json][timeout:25];
(
  node["amenity"="restaurant"](16.0,120.2,16.9,120.5);
  node["amenity"="cafe"](16.0,120.2,16.9,120.5);
  node["amenity"="fast_food"](16.0,120.2,16.9,120.5);
  node["amenity"="bar"](16.0,120.2,16.9,120.5);
  node["amenity"="food_court"](16.0,120.2,16.9,120.5);
);
```

### Smart Categorization

The app automatically categorizes restaurants based on:
- **Amenity tags**: cafe, restaurant, fast_food, bar, food_court
- **Cuisine tags**: seafood, filipino, greek, thai, mexican, etc.
- **Name patterns**: Identifies bakeries and other specialty establishments

### Municipality Detection

The app attempts to determine the municipality from:
- OpenStreetMap address tags (addr:city, addr:municipality)
- Address text analysis
- Falls back to "La Union" if specific municipality cannot be determined

## Project Structure

```
lib/
├── main.dart                          # App entry point
├── models/
│   └── restaurant.dart                # Restaurant data model with OSM parsing
├── providers/
│   ├── restaurant_provider.dart       # Restaurant state management
│   └── favorites_provider.dart        # Favorites state management
├── screens/
│   ├── dashboard_screen.dart          # Home dashboard
│   ├── map_screen.dart                # Interactive map view
│   └── favorites_screen.dart          # Saved favorites
├── services/
│   ├── osm_service.dart               # OpenStreetMap API integration
│   └── location_service.dart          # GPS & location utilities
└── widgets/
    └── filter_dialog.dart             # Filter UI component
```

## Features in Detail

### 1. Dashboard
- Quick overview of available restaurants
- Summary cards showing total restaurants and favorites
- List of nearby restaurants with distances
- Quick access to map, favorites, and search

### 2. Map View
- Interactive map centered on La Union
- Restaurant markers for all establishments
- Tap markers to view details
- Filter and search functionality
- Recenter button to return to your location
- Direct navigation to favorites

### 3. Search & Filter
- Text search across restaurant names, cuisines, and types
- Category filter (10 categories)
- Municipality filter
- Real-time results
- Distance-based sorting

### 4. Favorites
- Save restaurants for quick access
- Persistent storage using SharedPreferences
- Quick navigation and directions
- Remove or clear all favorites

## Data Accuracy

The app uses real-time data from OpenStreetMap, which means:
- ✅ Accurate GPS coordinates
- ✅ Community-maintained and updated
- ✅ Free and open-source data
- ⚠️ Data completeness depends on OSM contributors
- ⚠️ Some restaurants may not be in OSM database yet

**Help improve the data**: You can contribute to OpenStreetMap by adding missing restaurants at [openstreetmap.org](https://www.openstreetmap.org)

## Known Limitations

1. **Data Completeness**: Not all restaurants may be in OpenStreetMap
2. **API Rate Limits**: Overpass API has usage limits (usually not an issue for normal use)
3. **Internet Required**: Needs connection for initial data fetch and map tiles
4. **Municipality Detection**: May not always accurately detect specific municipality

## Troubleshooting

### No Restaurants Showing
- Check your internet connection
- Wait a moment for the API to respond
- Try refreshing by pulling down on the list

### Location Issues
- Ensure location permissions are granted
- Check if location services are enabled
- App will default to San Juan center if location unavailable

### Map Not Loading
- Check internet connection
- Verify OpenStreetMap tiles are accessible
- Try restarting the app

## Contributing

Want to help improve the app?
1. Report missing restaurants on OpenStreetMap
2. Submit bug reports or feature requests
3. Contribute code improvements
4. Share feedback on accuracy

## Future Enhancements

- [ ] Offline map caching
- [ ] User reviews and ratings
- [ ] Restaurant photos
- [ ] Operating hours display
- [ ] Contact information
- [ ] Menu previews
- [ ] Reservation integration
- [ ] Social sharing

## License

This project is for educational purposes and uses open-source data from OpenStreetMap.

## Credits

- Map data © [OpenStreetMap](https://www.openstreetmap.org) contributors
- Map tiles © OpenStreetMap
- Built with Flutter and flutter_map
