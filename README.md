# Assignment 15 — Google Maps & Route Visualization

A Flutter application that dynamically loads route and location data from a local JSON file (`assets/data/locations.json`), renders interactive markers and a connecting route polyline on Google Maps, and provides a responsive location list with camera controls.

## Features

- **Google Maps Integration**: Full interactive Google Maps view supporting zoom, pan/scroll, rotate, tilt, and map type switching (Normal, Satellite, Terrain).
- **Dynamic JSON Parsing**: Reads route metadata and ordered stop coordinates from `assets/data/locations.json` using structured Dart models (`RouteModel` and `LocationModel`) via `RouteService`—no hardcoded locations or polyline coordinates in UI code.
- **Dynamic Markers & Info Windows**: Automatically creates a `Marker` for each location with distinct color coding (Start, Waypoints, End, Selected) and displays the location name and description on tap.
- **Dynamic Route Polyline**: Draws a clearly visible `Polyline` connecting all locations in the exact JSON order.
- **Interactive Location Timeline UI**:
  - Displays all stops with order numbers, descriptions, coordinates, and stop-to-stop distances.
  - Selecting a location from the list smoothly animates the camera to that stop, opens its marker info window, highlights the list card, and displays a floating detail banner.
  - Responsive layout: side-by-side panel on desktop/web (`width >= 840px`) and map-above-list layout on mobile.
- **Camera Controls**:
  - **Automatic Bounds Fit**: Automatically adjusts the camera on load so all route locations are visible.
  - **Complete Route Button**: Fits the map camera to show the entire route.
  - **Reset Camera Button**: Resets the camera to the initial centered position and clears selection.

## Project Structure

```text
assets/
  data/
    locations.json                  # Instructor-provided route & location dataset
lib/
  core/
    theme/
      app_theme.dart                # Material 3 theme configuration
  models/
    location_model.dart             # Location data model & JSON serialization
    route_model.dart                # Route data model & JSON serialization
  services/
    route_service.dart              # Asset JSON loader & parser
  utils/
    map_utils.dart                  # Dynamic markers, polylines, bounds & distances
  widgets/
    location_card.dart              # Reusable timeline card for each stop
    location_list_section.dart      # Route summary header & scrollable list
    map_action_buttons.dart         # Complete Route, Reset Camera & Map Type controls
    selected_location_banner.dart   # Floating details card for selected stop
  screens/
    route_map_screen.dart           # Main responsive Google Maps screen
  main.dart                         # Application entry point
test/
  widget_test.dart                  # Unit & widget tests
screenshots/                        # Application screenshots & demo assets
```

## Setup Instructions

### Prerequisites

- Flutter SDK installed (`flutter doctor`)
- A Google Cloud project with **Maps JavaScript API** (for Web/Chrome) and/or **Maps SDK for Android** enabled

### 1. Clone & Install Dependencies

```bash
git clone https://github.com/monisha0665/Assignment_15-Google-Maps-Route-Visualization-.git
cd Assignment_15-Google-Maps-Route-Visualization-
flutter pub get
```

### 2. Configure Google Maps API Key

- **Web (Chrome)**: Ensure your Google Maps JavaScript API key is set in `web/index.html`:
  ```html
  <script src="https://maps.googleapis.com/maps/api/js?key=YOUR_GOOGLE_MAPS_API_KEY"></script>
  ```
- **Android**: Ensure your Maps SDK for Android key is set in `android/app/src/main/AndroidManifest.xml`:
  ```xml
  <meta-data
      android:name="com.google.android.geo.API_KEY"
      android:value="YOUR_GOOGLE_MAPS_API_KEY" />
  ```

### 3. Run the Application

```bash
# Run in Chrome (Web)
flutter run -d chrome

# Or run on an Android emulator / device
flutter run
```

### 4. Run Static Analysis & Tests

```bash
flutter analyze
flutter test
```

## Screenshots & Demo

Add your captured screenshots into the `screenshots/` directory and update the filenames below if needed:

| Complete Route View | Selected Location & Info Window |
| --- | --- |
| ![Complete Route View](screenshots/complete_route.png) | ![Selected Location](screenshots/selected_location.png) |

### Screen Recording Checklist

- [ ] Google Maps integration loaded with Khulna City Tour
- [ ] All 4 location markers visible from JSON
- [ ] Marker info window displaying name & description on tap
- [ ] Dynamic polyline connecting locations in order
- [ ] Selecting locations from the list, camera animation, Complete Route, and Reset Camera
