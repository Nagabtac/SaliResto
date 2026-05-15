# SaLi Resto App - Frameworks & Technologies Analysis

**Project:** SaLi Resto App  
**Type:** Flutter Mobile Application (Restaurant Finder)  
**Analysis Date:** May 15, 2026

---

## Core Framework

### Flutter SDK
- **Version:** SDK >=2.17.0 <4.0.0
- **Purpose:** Cross-platform mobile app development framework
- **UI Framework:** Material Design (Material 3)
- **Language:** Dart

---

## Primary Dependencies

### 1. State Management
- **provider** (^6.1.1)
  - Purpose: State management solution
  - Usage: Managing restaurant data and favorites across the app
  - Pattern: ChangeNotifierProvider with MultiProvider setup

### 2. Mapping & Location
- **flutter_map** (^6.1.0)
  - Purpose: Interactive map widget for Flutter
  - Integration: OpenStreetMap tiles
  - Features: Custom markers, user location display

- **latlong2** (^0.9.1)
  - Purpose: Latitude/longitude calculations and conversions
  - Usage: Geographic coordinate handling

- **geolocator** (^10.1.0)
  - Purpose: Device location services
  - Features: GPS positioning, location permissions, distance calculations

### 3. Networking & Data
- **http** (^1.1.0)
  - Purpose: HTTP client for API requests
  - Usage: Fetching restaurant data from OpenStreetMap Overpass API

### 4. Data Persistence
- **shared_preferences** (^2.2.2)
  - Purpose: Local key-value storage
  - Usage: Saving user favorites and app preferences

### 5. External Integration
- **url_launcher** (^6.2.2)
  - Purpose: Launch external URLs and apps
  - Usage: Opening restaurant websites, phone dialer, navigation apps

---

## Development Tools

### Code Quality
- **flutter_lints** (^3.0.0)
  - Purpose: Official Flutter linting rules
  - Configuration: Defined in `analysis_options.yaml`
  - Enforces: Flutter best practices and code standards

### Testing
- **flutter_test** (SDK)
  - Purpose: Unit and widget testing framework
  - Built-in: Comes with Flutter SDK

---

## Platform-Specific Technologies

### Android
- **Build System:** Gradle with Kotlin DSL (build.gradle.kts)
- **Language:** Kotlin
- **Compile SDK:** Managed by Flutter plugin
- **Min SDK:** Managed by Flutter plugin
- **Target SDK:** Managed by Flutter plugin
- **Java Version:** Java 17 (sourceCompatibility & targetCompatibility)
- **Kotlin JVM Target:** Java 17
- **Namespace:** com.example.sali_resto_app
- **Plugins:**
  - com.android.application
  - kotlin-android
  - dev.flutter.flutter-gradle-plugin

### iOS
- Not configured in current project structure

### Web
- **Assets:** Favicon, icons, manifest.json
- **PWA Support:** Basic web manifest configured

---

## Architecture Patterns

### Design Patterns Used
1. **Provider Pattern** - State management
2. **Repository Pattern** - Data access through services
3. **Service Layer** - Separation of business logic
   - LocationService: GPS and location handling
   - OsmService: OpenStreetMap API integration

### Project Structure
```
lib/
├── main.dart              # App entry point
├── models/                # Data models
│   └── restaurant.dart
├── providers/             # State management
│   ├── favorites_provider.dart
│   └── restaurant_provider.dart
├── screens/               # UI screens
│   ├── dashboard_screen.dart
│   ├── favorites_screen.dart
│   └── map_screen.dart
├── services/              # Business logic
│   ├── location_service.dart
│   └── osm_service.dart
└── widgets/               # Reusable components
    └── filter_dialog.dart
```

---

## External APIs & Services

### OpenStreetMap (OSM)
- **API:** Overpass API
- **Purpose:** Restaurant data retrieval
- **Data Format:** JSON
- **Features:** POI search, geographic queries

### Map Tiles
- **Provider:** OpenStreetMap
- **Protocol:** HTTPS tile server
- **Format:** Raster tiles (PNG)

---

## Key Features Enabled by Frameworks

1. **Real-time Location Tracking** (geolocator)
2. **Interactive Maps** (flutter_map + OSM)
3. **Persistent Favorites** (shared_preferences)
4. **Restaurant Search & Filtering** (http + provider)
5. **External Navigation** (url_launcher)
6. **Cross-platform Support** (Flutter)
7. **Reactive UI Updates** (provider)

---

## Development Environment

### Required Tools
- Flutter SDK (>=2.17.0)
- Dart SDK (included with Flutter)
- Android Studio / Xcode (for platform builds)
- Gradle 8.x (for Android builds)

### Supported Platforms
- ✅ Android
- ⚠️ iOS (not configured)
- ✅ Web (basic support)
- ❌ Desktop (not configured)

---

## Security & Permissions

### Android Permissions Required
- ACCESS_FINE_LOCATION
- ACCESS_COARSE_LOCATION
- INTERNET

### iOS Permissions Required
- NSLocationWhenInUseUsageDescription
- NSLocationAlwaysUsageDescription

---

## Performance Considerations

### Optimizations
- Material Design 3 with adaptive platform density
- Lazy loading of restaurant data
- Local caching with shared_preferences
- Efficient state management with provider

### Potential Bottlenecks
- Network requests to Overpass API
- Map tile loading
- Large restaurant datasets

---

## Recommendations

### Immediate Improvements
1. Add error handling and retry logic for network requests
2. Implement caching strategy for map tiles
3. Add loading states and skeleton screens
4. Configure iOS platform support

### Future Enhancements
1. Consider upgrading to Riverpod for more advanced state management
2. Add offline mode with local database (sqflite)
3. Implement analytics (Firebase Analytics)
4. Add crash reporting (Sentry/Firebase Crashlytics)
5. Consider adding backend API for enhanced features

---

## Version Compatibility

| Framework | Current Version | Latest Stable | Status |
|-----------|----------------|---------------|--------|
| Flutter SDK | >=2.17.0 | Check flutter.dev | ✅ Compatible |
| provider | ^6.1.1 | 6.1.2 | ✅ Up to date |
| flutter_map | ^6.1.0 | 7.0.2 | ⚠️ Major update available |
| geolocator | ^10.1.0 | 13.0.2 | ⚠️ Updates available |
| http | ^1.1.0 | 1.2.2 | ✅ Recent |
| shared_preferences | ^2.2.2 | 2.3.3 | ✅ Recent |

---

## Summary

This is a well-structured Flutter application using modern, stable frameworks for building a restaurant finder app. The architecture follows Flutter best practices with clear separation of concerns through providers, services, and models. The app leverages OpenStreetMap for free, open-source mapping capabilities and uses standard Flutter packages for common functionality.

**Strengths:**
- Clean architecture with proper separation
- Reliable, well-maintained dependencies
- Cross-platform capability
- Open-source mapping solution

**Areas for Growth:**
- iOS platform configuration
- Enhanced error handling
- Offline capabilities
- Backend integration for scalability
