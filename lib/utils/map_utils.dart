import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../models/location_model.dart';
import '../models/route_model.dart';

class MapUtils {
  const MapUtils._();

  static const double initialZoom = 12.8;
  static const double selectedLocationZoom = 15.8;
  static const double routeBoundsPadding = 72.0;
  static const Color routeLineColor = Color(0xFF1A73E8);
  static const int routeLineWidth = 5;

  static MarkerId markerIdFor(LocationModel location) {
    return MarkerId('location_${location.id}');
  }

  static CameraPosition getInitialCameraPosition(
    List<LocationModel> locations,
  ) {
    if (locations.isEmpty) {
      return const CameraPosition(target: LatLng(0, 0), zoom: 2.0);
    }

    var totalLat = 0.0;
    var totalLng = 0.0;
    for (final location in locations) {
      totalLat += location.latitude;
      totalLng += location.longitude;
    }

    return CameraPosition(
      target: LatLng(
        totalLat / locations.length,
        totalLng / locations.length,
      ),
      zoom: initialZoom,
    );
  }

  static LatLngBounds calculateBounds(List<LocationModel> locations) {
    assert(locations.isNotEmpty, 'Cannot calculate bounds for an empty list.');

    var minLat = locations.first.latitude;
    var maxLat = locations.first.latitude;
    var minLng = locations.first.longitude;
    var maxLng = locations.first.longitude;

    for (final location in locations.skip(1)) {
      minLat = math.min(minLat, location.latitude);
      maxLat = math.max(maxLat, location.latitude);
      minLng = math.min(minLng, location.longitude);
      maxLng = math.max(maxLng, location.longitude);
    }

    if (minLat == maxLat) {
      minLat -= 0.005;
      maxLat += 0.005;
    }
    if (minLng == maxLng) {
      minLng -= 0.005;
      maxLng += 0.005;
    }

    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }

  static Set<Marker> buildMarkers({
    required List<LocationModel> locations,
    required int? selectedLocationId,
    required ValueChanged<LocationModel> onMarkerTap,
  }) {
    return locations.asMap().entries.map((entry) {
      final index = entry.key;
      final location = entry.value;
      final isSelected = location.id == selectedLocationId;
      final isStart = index == 0;
      final isEnd = index == locations.length - 1;

      final double markerHue;
      if (isSelected) {
        markerHue = BitmapDescriptor.hueAzure;
      } else if (isStart) {
        markerHue = BitmapDescriptor.hueGreen;
      } else if (isEnd) {
        markerHue = BitmapDescriptor.hueRed;
      } else {
        markerHue = BitmapDescriptor.hueOrange;
      }

      return Marker(
        markerId: markerIdFor(location),
        position: location.latLng,
        infoWindow: InfoWindow(
          title: '${index + 1}. ${location.name}',
          snippet: location.description,
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(markerHue),
        onTap: () => onMarkerTap(location),
      );
    }).toSet();
  }

  static Set<Polyline> buildRoutePolylines({
    required RouteModel route,
    bool showRoute = true,
  }) {
    if (!showRoute || route.locations.length < 2) {
      return const <Polyline>{};
    }

    return {
      Polyline(
        polylineId: PolylineId('route_${route.id}'),
        points: route.locations.map((location) => location.latLng).toList(),
        color: routeLineColor,
        width: routeLineWidth,
        startCap: Cap.roundCap,
        endCap: Cap.roundCap,
        jointType: JointType.round,
        geodesic: true,
      ),
    };
  }

  static double calculateDistanceKm(LocationModel from, LocationModel to) {
    const earthRadiusKm = 6371.0;
    final dLat = _degreesToRadians(to.latitude - from.latitude);
    final dLng = _degreesToRadians(to.longitude - from.longitude);
    final lat1 = _degreesToRadians(from.latitude);
    final lat2 = _degreesToRadians(to.latitude);

    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1) *
            math.cos(lat2) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double calculateTotalDistanceKm(List<LocationModel> locations) {
    if (locations.length < 2) return 0;
    var total = 0.0;
    for (var i = 0; i < locations.length - 1; i++) {
      total += calculateDistanceKm(locations[i], locations[i + 1]);
    }
    return total;
  }

  static double _degreesToRadians(double degrees) => degrees * math.pi / 180.0;
}
