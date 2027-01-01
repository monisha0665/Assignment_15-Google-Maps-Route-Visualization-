import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../models/location_model.dart';
import '../models/route_model.dart';
import '../services/route_service.dart';
import '../utils/map_utils.dart';
import '../widgets/location_list_section.dart';
import '../widgets/map_action_buttons.dart';
import '../widgets/selected_location_banner.dart';

class RouteMapScreen extends StatefulWidget {
  const RouteMapScreen({super.key, this.routeService});

  final RouteService? routeService;

  @override
  State<RouteMapScreen> createState() => _RouteMapScreenState();
}

class _RouteMapScreenState extends State<RouteMapScreen> {
  static const double _wideLayoutBreakpoint = 840.0;
  static const double _sidebarWidth = 380.0;

  late final RouteService _routeService;
  GoogleMapController? _mapController;

  RouteModel? _route;
  int? _selectedLocationId;
  MapType _mapType = MapType.normal;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _routeService = widget.routeService ?? RouteService();
    _loadRouteData();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  LocationModel? get _selectedLocation {
    final route = _route;
    final id = _selectedLocationId;
    if (route == null || id == null) return null;
    for (final location in route.locations) {
      if (location.id == id) return location;
    }
    return null;
  }

  int get _selectedStopNumber {
    final route = _route;
    final id = _selectedLocationId;
    if (route == null || id == null) return 0;
    return route.locations.indexWhere((loc) => loc.id == id) + 1;
  }

  Future<void> _loadRouteData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final route = await _routeService.loadRoute();
      if (!mounted) return;
      setState(() {
        _route = route;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to load route data: $error';
        _isLoading = false;
      });
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fitAllRouteLocations();
    });
  }

  Future<void> _fitAllRouteLocations() async {
    final route = _route;
    final controller = _mapController;
    if (route == null || route.locations.isEmpty || controller == null) {
      return;
    }

    final bounds = MapUtils.calculateBounds(route.locations);
    await controller.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, MapUtils.routeBoundsPadding),
    );
  }

  Future<void> _showCompleteRoute() async {
    setState(() {
      _selectedLocationId = null;
    });
    await _fitAllRouteLocations();
  }

  Future<void> _resetMapCamera() async {
    final route = _route;
    final controller = _mapController;
    if (route == null || controller == null) return;

    setState(() {
      _selectedLocationId = null;
    });

    final initialPosition = MapUtils.getInitialCameraPosition(route.locations);
    await controller.animateCamera(
      CameraUpdate.newCameraPosition(initialPosition),
    );
  }

  void _toggleMapType() {
    setState(() {
      _mapType = switch (_mapType) {
        MapType.normal => MapType.satellite,
        MapType.satellite => MapType.terrain,
        _ => MapType.normal,
      };
    });
  }

  Future<void> _selectLocation(LocationModel location) async {
    setState(() {
      _selectedLocationId = location.id;
    });

    final controller = _mapController;
    if (controller == null) return;

    await controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: location.latLng,
          zoom: MapUtils.selectedLocationZoom,
        ),
      ),
    );
    await controller.showMarkerInfoWindow(MapUtils.markerIdFor(location));
  }

  void _onMarkerTapped(LocationModel location) {
    setState(() {
      _selectedLocationId = location.id;
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedLocationId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.map_rounded, color: colorScheme.primary, size: 24),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _route?.name ?? 'Route Visualization',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          if (_route != null) ...[
            TextButton.icon(
              onPressed: _showCompleteRoute,
              icon: const Icon(Icons.route_rounded, size: 18),
              label: const Text('Full Route'),
            ),
            IconButton(
              onPressed: _resetMapCamera,
              tooltip: 'Reset Camera',
              icon: const Icon(Icons.restart_alt_rounded),
            ),
            const SizedBox(width: 6),
          ],
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _loadRouteData,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final route = _route!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= _wideLayoutBreakpoint;
        final mapView = _buildMapSection(route);

        if (isWide) {
          return Row(
            children: [
              SizedBox(
                width: _sidebarWidth,
                child: LocationListSection(
                  route: route,
                  selectedLocationId: _selectedLocationId,
                  onLocationSelected: _selectLocation,
                  isSidebar: true,
                ),
              ),
              Expanded(child: mapView),
            ],
          );
        }

        return Column(
          children: [
            Expanded(flex: 5, child: mapView),
            Expanded(
              flex: 4,
              child: LocationListSection(
                route: route,
                selectedLocationId: _selectedLocationId,
                onLocationSelected: _selectLocation,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMapSection(RouteModel route) {
    final markers = MapUtils.buildMarkers(
      locations: route.locations,
      selectedLocationId: _selectedLocationId,
      onMarkerTap: _onMarkerTapped,
    );
    final polylines = MapUtils.buildRoutePolylines(route: route);
    final selectedLocation = _selectedLocation;

    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: MapUtils.getInitialCameraPosition(
            route.locations,
          ),
          mapType: _mapType,
          onMapCreated: _onMapCreated,
          markers: markers,
          polylines: polylines,
          zoomGesturesEnabled: true,
          scrollGesturesEnabled: true,
          rotateGesturesEnabled: true,
          tiltGesturesEnabled: true,
          zoomControlsEnabled: true,
          mapToolbarEnabled: true,
        ),
        Positioned(
          top: 14,
          right: 14,
          child: MapActionButtons(
            mapType: _mapType,
            onShowCompleteRoute: _showCompleteRoute,
            onResetCamera: _resetMapCamera,
            onToggleMapType: _toggleMapType,
          ),
        ),
        if (selectedLocation != null)
          Positioned(
            left: 14,
            right: 72,
            bottom: 14,
            child: Align(
              alignment: Alignment.bottomLeft,
              child: SelectedLocationBanner(
                location: selectedLocation,
                stopNumber: _selectedStopNumber,
                onClose: _clearSelection,
              ),
            ),
          ),
      ],
    );
  }
}
