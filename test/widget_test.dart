import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:assignment15/models/location_model.dart';
import 'package:assignment15/models/route_model.dart';
import 'package:assignment15/services/route_service.dart';
import 'package:assignment15/utils/map_utils.dart';
import 'package:assignment15/widgets/location_list_section.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('RouteService & JSON Parsing', () {
    test('loads and parses assets/data/locations.json accurately', () async {
      final service = RouteService();
      final route = await service.loadRoute();

      expect(route.id, 101);
      expect(route.name, 'Khulna City Tour');
      expect(route.locations.length, 4);

      expect(route.locations[0].name, 'Khulna Railway Station');
      expect(route.locations[0].latitude, 22.8456);
      expect(route.locations[0].longitude, 89.5403);

      expect(route.locations[1].name, 'Khulna University');
      expect(route.locations[2].name, 'Shibbari More');
      expect(route.locations[3].name, 'Khulna Medical College');
    });
  });

  group('MapUtils', () {
    const sampleRoute = RouteModel(
      id: 101,
      name: 'Khulna City Tour',
      locations: [
        LocationModel(
          id: 1,
          name: 'Khulna Railway Station',
          description: 'Starting point of the journey',
          latitude: 22.8456,
          longitude: 89.5403,
        ),
        LocationModel(
          id: 2,
          name: 'Khulna University',
          description: 'Educational institution',
          latitude: 22.8016,
          longitude: 89.5342,
        ),
        LocationModel(
          id: 3,
          name: 'Shibbari More',
          description: 'Popular city intersection',
          latitude: 22.8166,
          longitude: 89.5501,
        ),
        LocationModel(
          id: 4,
          name: 'Khulna Medical College',
          description: 'Medical institution',
          latitude: 22.8215,
          longitude: 89.5605,
        ),
      ],
    );

    test('generates markers dynamically with title and description', () {
      LocationModel? tapped;
      final markers = MapUtils.buildMarkers(
        locations: sampleRoute.locations,
        selectedLocationId: 2,
        onMarkerTap: (loc) => tapped = loc,
      );

      expect(markers.length, 4);
      final firstMarker = markers.firstWhere(
        (m) => m.markerId.value == 'location_1',
      );
      expect(firstMarker.position.latitude, 22.8456);
      expect(firstMarker.position.longitude, 89.5403);
      expect(firstMarker.infoWindow.title, '1. Khulna Railway Station');
      expect(firstMarker.infoWindow.snippet, 'Starting point of the journey');

      firstMarker.onTap?.call();
      expect(tapped?.id, 1);
    });

    test('generates polyline dynamically in JSON location order', () {
      final polylines = MapUtils.buildRoutePolylines(route: sampleRoute);

      expect(polylines.length, 1);
      final routeLine = polylines.first;
      expect(routeLine.points.length, 4);
      expect(routeLine.points[0].latitude, 22.8456);
      expect(routeLine.points[1].latitude, 22.8016);
      expect(routeLine.points[2].latitude, 22.8166);
      expect(routeLine.points[3].latitude, 22.8215);
    });

    test('calculates enclosing LatLngBounds for all locations', () {
      final bounds = MapUtils.calculateBounds(sampleRoute.locations);

      expect(bounds.southwest.latitude, 22.8016);
      expect(bounds.southwest.longitude, 89.5342);
      expect(bounds.northeast.latitude, 22.8456);
      expect(bounds.northeast.longitude, 89.5605);
    });
  });

  group('LocationListSection Widget', () {
    const sampleRoute = RouteModel(
      id: 101,
      name: 'Khulna City Tour',
      locations: [
        LocationModel(
          id: 1,
          name: 'Khulna Railway Station',
          description: 'Starting point of the journey',
          latitude: 22.8456,
          longitude: 89.5403,
        ),
        LocationModel(
          id: 2,
          name: 'Khulna University',
          description: 'Educational institution',
          latitude: 22.8016,
          longitude: 89.5342,
        ),
      ],
    );

    testWidgets('renders locations and highlights selected item', (
      tester,
    ) async {
      LocationModel? selected;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LocationListSection(
              route: sampleRoute,
              selectedLocationId: 1,
              onLocationSelected: (loc) => selected = loc,
            ),
          ),
        ),
      );

      expect(find.text('Khulna City Tour'), findsOneWidget);
      expect(find.text('Khulna Railway Station'), findsOneWidget);
      expect(find.text('Starting point of the journey'), findsOneWidget);
      expect(find.text('Selected'), findsOneWidget);

      await tester.tap(find.text('Khulna University'));
      await tester.pump();
      expect(selected?.id, 2);
    });
  });
}
