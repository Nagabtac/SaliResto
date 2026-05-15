# Navigation Troubleshooting Guide

## Issue
Navigate button still redirects to Google Maps instead of showing in-app blue route line.

## Possible Causes

### 1. Hot Reload vs Hot Restart
**Problem**: Hot reload doesn't always update all code changes, especially state variables.

**Solution**: 
```bash
# Stop the app completely
# Then restart with:
flutter run -d chrome
```

Or press `R` (capital R) in the terminal for hot restart instead of `r` (lowercase).

### 2. Browser Cache
**Problem**: Browser might be caching old JavaScript code.

**Solution**:
1. Open Chrome DevTools (F12)
2. Right-click the refresh button
3. Select "Empty Cache and Hard Reload"
4. Or use Ctrl+Shift+R (Windows) / Cmd+Shift+R (Mac)

### 3. Multiple Instances
**Problem**: Multiple versions of the app might be running.

**Solution**:
1. Close all Chrome tabs with the app
2. Stop the Flutter process (Ctrl+C in terminal)
3. Run `flutter clean`
4. Run `flutter pub get`
5. Run `flutter run -d chrome`

## Verification Steps

### Step 1: Check the Code
Open `lib/screens/map_screen.dart` and verify line ~313:

```dart
ElevatedButton.icon(
  onPressed: () {
    _startNavigation(restaurant);  // Should call this, NOT _openExternalMap
    Navigator.pop(context);
  },
  icon: Icon(Icons.navigation),
  label: Text("Navigate"),
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.blue,
    foregroundColor: Colors.white,
  ),
),
```

### Step 2: Check for _startNavigation Method
Search for this method in `lib/screens/map_screen.dart` (around line 357):

```dart
void _startNavigation(restaurant) {
  final provider = context.read<RestaurantProvider>();
  if (provider.userLocation == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Location not available')),
    );
    return;
  }

  setState(() {
    _navigationDestination = LatLng(restaurant.latitude, restaurant.longitude);
    _routePoints = [
      provider.userLocation!,
      _navigationDestination!,
    ];
  });
  // ... rest of method
}
```

### Step 3: Check State Variables
At the top of `_MapScreenState` class (around line 15):

```dart
class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  LatLng? _navigationDestination;  // Should be here
  List<LatLng> _routePoints = [];  // Should be here
```

### Step 4: Check PolylineLayer
In the FlutterMap children (around line 85):

```dart
/// 🔵 NAVIGATION ROUTE LINE
if (_routePoints.isNotEmpty)
  PolylineLayer(
    polylines: [
      Polyline(
        points: _routePoints,
        color: Colors.blue,
        strokeWidth: 4.0,
      ),
    ],
  ),
```

## Testing the Fix

### Test 1: Map Screen Navigation
1. Open the app
2. Click on any restaurant marker
3. Details panel should open
4. Click the blue "Navigate" button
5. **Expected**: Blue line appears, map zooms
6. **Not Expected**: Opens Google Maps

### Test 2: Stop Navigation
1. After starting navigation (blue line visible)
2. Red floating button should appear on right side
3. Click the red stop button
4. **Expected**: Blue line disappears
5. **Expected**: SnackBar says "Navigation stopped"

### Test 3: Multiple Navigations
1. Start navigation to Restaurant A
2. Blue line appears
3. Click another restaurant marker
4. Click "Navigate" on Restaurant B
5. **Expected**: Old line disappears, new line to Restaurant B appears

## Common Issues

### Issue 1: "Location not available" message
**Cause**: User location not loaded yet
**Solution**: Wait a few seconds for location to load, or grant location permission

### Issue 2: No blue line appears
**Cause**: State not updating or PolylineLayer not rendering
**Solution**: 
1. Check browser console for errors (F12)
2. Verify `_routePoints` is being populated
3. Do a full restart

### Issue 3: Button still opens Google Maps
**Cause**: Old code still running
**Solution**: 
1. Stop the app completely
2. Run `flutter clean`
3. Run `flutter pub get`
4. Run `flutter run -d chrome`
5. Hard refresh browser (Ctrl+Shift+R)

## Debug Mode

Add this temporary debug code to verify the method is being called:

```dart
void _startNavigation(restaurant) {
  print('🚀 _startNavigation called for: ${restaurant.name}');
  
  final provider = context.read<RestaurantProvider>();
  if (provider.userLocation == null) {
    print('❌ No user location available');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Location not available')),
    );
    return;
  }

  print('✅ Creating route from ${provider.userLocation} to ${restaurant.latitude}, ${restaurant.longitude}');
  
  setState(() {
    _navigationDestination = LatLng(restaurant.latitude, restaurant.longitude);
    _routePoints = [
      provider.userLocation!,
      _navigationDestination!,
    ];
  });
  
  print('✅ Route points: $_routePoints');
  // ... rest of method
}
```

Then check the browser console (F12 → Console tab) when you click Navigate.

## Expected Console Output

When clicking Navigate, you should see:
```
🚀 _startNavigation called for: Kabrito's Grill and Restaurant
✅ Creating route from LatLng(16.6765, 120.3412) to 16.6182, 120.3171
✅ Route points: [LatLng(16.6765, 120.3412), LatLng(16.6182, 120.3171)]
```

If you see this, the method is being called correctly.

## If Still Not Working

### Nuclear Option: Complete Rebuild

```bash
# 1. Stop the app
Ctrl+C

# 2. Clean everything
flutter clean

# 3. Get dependencies
flutter pub get

# 4. Close all browser tabs

# 5. Restart
flutter run -d chrome

# 6. In the browser, hard refresh
Ctrl+Shift+R (Windows/Linux)
Cmd+Shift+R (Mac)
```

### Check File Saved
Make sure the file is actually saved:
1. Look for the dot (•) next to the filename in your editor
2. If there's a dot, the file has unsaved changes
3. Save the file (Ctrl+S)

### Check Correct File
Make sure you're editing the right file:
- File should be: `lib/screens/map_screen.dart`
- Not: `lib/screens/favorites_screen.dart` (this one still uses external navigation)

## Favorites Screen Note

The favorites screen (`lib/screens/favorites_screen.dart`) still uses external navigation. This is intentional - it opens Google Maps when you click "Navigate" from the favorites list.

Only the map screen has in-app navigation with the blue line.

## Contact Points

If the issue persists:
1. Check the browser console for JavaScript errors
2. Verify the Flutter version: `flutter --version`
3. Try on a different browser
4. Try on mobile device instead of web

## Success Indicators

You'll know it's working when:
- ✅ Blue line appears on map
- ✅ Map zooms to show full route
- ✅ Red stop button appears (floating)
- ✅ SnackBar says "Navigation started to [Restaurant Name]"
- ✅ No Google Maps tab opens
- ✅ Clicking stop removes the blue line
