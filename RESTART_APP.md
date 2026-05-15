# How to Restart the App Properly

## The Issue
The navigate button code has been updated, but you're still seeing the old behavior (opening Google Maps). This happens because the browser is caching the old JavaScript code.

## Quick Fix (Try This First)

### Option 1: Hot Restart
In your terminal where Flutter is running:
1. Press `R` (capital R, not lowercase r)
2. Wait for "Restarted application"
3. In the browser, press `Ctrl+Shift+R` (hard refresh)

### Option 2: Full Restart
```bash
# 1. Stop the current app (in terminal)
Ctrl+C

# 2. Restart
flutter run -d chrome

# 3. When browser opens, hard refresh
Ctrl+Shift+R
```

## Complete Clean Rebuild (If Quick Fix Doesn't Work)

```bash
# 1. Stop the app
Ctrl+C

# 2. Clean build files
flutter clean

# 3. Get dependencies
flutter pub get

# 4. Close ALL browser tabs with the app

# 5. Restart
flutter run -d chrome

# 6. Hard refresh in browser
Ctrl+Shift+R (Windows/Linux)
Cmd+Shift+R (Mac)
```

## How to Verify It's Working

After restarting, test the navigation:

1. **Click any restaurant marker** on the map
2. **Click the blue "Navigate" button**
3. **You should see**:
   - ✅ A blue line from your location to the restaurant
   - ✅ Map zooms to show both points
   - ✅ A red stop button appears (floating on right)
   - ✅ SnackBar message: "Navigation started to [Restaurant Name]"
   - ✅ Details panel closes
   - ❌ NO Google Maps tab opens

4. **Click the red stop button**
5. **You should see**:
   - ✅ Blue line disappears
   - ✅ SnackBar message: "Navigation stopped"

## Still Not Working?

### Check Browser Console
1. Press `F12` to open DevTools
2. Go to Console tab
3. Click Navigate button
4. Look for any error messages

### Try Different Browser
```bash
# Stop current app
Ctrl+C

# Run on Edge instead
flutter run -d edge
```

### Check File is Saved
- Look at `lib/screens/map_screen.dart` in your editor
- Make sure there's NO dot (•) next to the filename
- If there is, press `Ctrl+S` to save

## Why This Happens

Flutter web compiles Dart to JavaScript. When you make changes:
- **Hot Reload** (`r`): Updates some code, but not all
- **Hot Restart** (`R`): Restarts the app with new code
- **Full Rebuild**: Recompiles everything from scratch

For major changes like adding new methods, you need at least a Hot Restart, sometimes a full rebuild.

## The Code is Correct

I've verified the code in `lib/screens/map_screen.dart`:
- Line 314: `_startNavigation(restaurant);` ✅
- Line 357: `void _startNavigation(restaurant) {` ✅
- Line 18: `List<LatLng> _routePoints = [];` ✅
- Line 87: `PolylineLayer` with blue line ✅

The code is there, it just needs to be recompiled and the browser cache cleared.

## Quick Command Sequence

Copy and paste this into your terminal:

```bash
# Stop app (Ctrl+C first), then:
flutter clean && flutter pub get && flutter run -d chrome
```

Then in the browser: `Ctrl+Shift+R`

That should do it! 🚀
