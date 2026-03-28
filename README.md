# SaLi Resto App

A Flutter restaurant finder app using OpenStreetMap data to help users discover nearby restaurants.

## Features

- 🗺️ Interactive map with restaurant markers
- 📍 Real-time location tracking
- 🔍 Search restaurants by name or cuisine
- 🎯 Advanced filtering (distance, cuisine, open now)
- ⭐ Favorites system with local storage
- 🧭 External navigation integration
- 📱 Responsive UI with dashboard overview

## Tech Stack

- **Frontend**: Flutter
- **Maps**: OpenStreetMap with flutter_map
- **Data Source**: Overpass API (OSM data)
- **State Management**: Provider
- **Location**: Geolocator
- **Storage**: SharedPreferences

## Setup Instructions

### Prerequisites
- Flutter SDK (>=2.17.0)
- Android Studio / VS Code
- Android device or emulator

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd sali_resto_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### Permissions

The app requires location permissions to function properly. On first launch, grant location access when prompted.

## App Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   └── restaurant.dart       # Restaurant data model
├── providers/
│   ├── restaurant_provider.dart  # Restaurant state management
│   └── favorites_provider.dart   # Favorites state management
├── screens/
│   ├── dashboard_screen.dart     # Home dashboard
│   ├── map_screen.dart          # Interactive map
│   └── favorites_screen.dart    # Saved restaurants
├── services/
│   ├── osm_service.dart         # OpenStreetMap API calls
│   └── location_service.dart    # Location utilities
└── widgets/
    └── filter_dialog.dart       # Filter options UI
```

## Key Features Implementation

### 1. Map Display
- Uses OpenStreetMap tiles via flutter_map
- Shows user location and restaurant markers
- Supports zoom, pan, and marker clustering

### 2. Restaurant Data
- Fetches data from Overpass API (OpenStreetMap)
- Parses restaurant information (name, cuisine, location)
- Handles API rate limits with fallback data

### 3. Search & Filter
- Text-based search for restaurant names
- Filter by distance, cuisine type, and opening hours
- Real-time results updating

### 4. Favorites System
- Local storage using SharedPreferences
- Add/remove restaurants from favorites
- Persistent across app sessions

### 5. Navigation
- Integration with external map apps
- Direct navigation to restaurant locations

## API Usage

The app uses the Overpass API to query OpenStreetMap data:

```dart
// Example query for nearby restaurants
[out:json][timeout:25];
(
  node["amenity"="restaurant"](around:1000,lat,lon);
  node["amenity"="cafe"](around:1000,lat,lon);
  node["amenity"="fast_food"](around:1000,lat,lon);
);
out;
```

## Known Limitations

1. **Data Completeness**: OSM data may be incomplete in some areas
2. **Rate Limits**: Overpass API has usage limits
3. **Opening Hours**: Limited parsing of complex opening hour formats
4. **Offline Mode**: Requires internet connection for map tiles and data

## Future Enhancements

- [ ] Offline map caching
- [ ] User reviews and ratings
- [ ] Photo integration
- [ ] Route planning
- [ ] Push notifications for nearby restaurants
- [ ] Social features (sharing, recommendations)

## Troubleshooting

### Location Issues
- Ensure location permissions are granted
- Check if location services are enabled on device
- Try restarting the app if location doesn't update

### Map Loading Issues
- Check internet connection
- Verify OpenStreetMap tiles are accessible
- Clear app cache if tiles don't load

### API Errors
- Overpass API may be temporarily unavailable
- App will show fallback data in case of API failures
- Check console logs for detailed error messages

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.