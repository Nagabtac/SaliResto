Tech Stack (Recommended)
Flutter (UI)
GPS: OpenStreetMap
Flutter Map (or flutter_map)
Backend spring boot
API: Overpass API (for OSM data)
database: posgressql
psql credentials:
username=postgres
password=1234


🔑 Core Features (MVP)
1. 🗺️ Map Display

Goal: Show interactive map with restaurant markers

Functions
initializeMap()
getUserLocation()
loadMapTiles()
fetchNearbyRestaurants(lat, lon)
displayMarkers(restaurants)
Notes
Use OSM tile layer
Add clustering for performance
2. 📍 Restaurant Markers

Goal: Show clickable pins

Functions
createMarker(restaurantData)
onMarkerTap(restaurantId)
highlightSelectedMarker()
Marker Data
Name
Cuisine
Rating (if available)
Coordinates
3. 📄 Restaurant Details Panel

Goal: Bottom sheet or page with info

Functions
openRestaurantDetails(id)
getRestaurantDetails(id)
displayDetailsUI(data)
UI Includes
Name
Address
Tags (e.g. cafe, fast food)
Open/close status (if available)
4. 🔍 Search Feature

Goal: Find restaurants by name or type

Functions
searchRestaurants(query)
filterRestaurantsByKeyword()
Example Queries
“milk tea”
“samgyupsal”
“coffee”
5. 🎯 Filter System

Goal: Refine map results

Filters
Distance
Category (cafe, fast food, fine dining)
Open now
Functions
applyFilters(filterOptions)
updateMapMarkers(filteredResults)
6. 📍 User Location + Recenter

Goal: Improve UX

Functions
trackUserLocation()
recenterMap()
7. ⭐ Favorites (Optional MVP+)

Goal: Save restaurants

Functions
addToFavorites(id)
removeFromFavorites(id)
getFavorites()
8. 🧭 Navigation (External)

Goal: Open directions in maps app

Functions
openInExternalMap(lat, lon)
⚙️ Data Fetching (Important)

Use Overpass API (OSM query language)

Sample Query Concept
node["amenity"="restaurant"](around:1000, LAT, LON);
out;
Flutter Function
Future<List<Restaurant>> fetchNearbyRestaurants(double lat, double lon) async {
  final url = "https://overpass-api.de/api/interpreter";
  final query = """
    [out:json];
    node["amenity"="restaurant"](around:1000,$lat,$lon);
    out;
  """;

  final response = await http.post(Uri.parse(url), body: query);
  final data = jsonDecode(response.body);

  return parseRestaurants(data);
}
🧩 UI Structure (Flutter)
Screens
MapScreen (Main)
Map widget
Floating search bar
Filter button
RestaurantDetailScreen
Modal / bottom sheet
FavoritesScreen
List view
📦 Suggested Packages
flutter_map
latlong2
geolocator
http
provider or riverpod
🚀 Advanced Features (Future)
🔥 Smart Recommendations
Based on user history
“Trending near you”
🧠 AI Search
Natural language:
“cheap ramen near me”
📸 Photos Integration
Use external APIs (Google Places / Yelp if allowed)
🧾 Reviews System
User-generated ratings
🧭 Route Preview
Show path directly on map
🏗️ Suggested Folder Structure
lib/
 ├── models/
 ├── services/
 │    ├── osm_service.dart
 │    ├── location_service.dart
 ├── screens/
 ├── widgets/
 ├── providers/
⚠️ Key Challenges
OSM data inconsistency (some places missing info)
Rate limits (Overpass API)
Marker clustering performance
Location permissions
✅ MVP Checklist
 Map loads
 User location works
 Restaurants appear
 Marker tap works
 Basic search works