import 'package:flutter/material.dart';

import '../models/location_model.dart';
import '../models/route_model.dart';
import '../utils/map_utils.dart';
import 'location_card.dart';

class LocationListSection extends StatelessWidget {
  const LocationListSection({
    super.key,
    required this.route,
    required this.selectedLocationId,
    required this.onLocationSelected,
    this.isSidebar = false,
  });

  final RouteModel route;
  final int? selectedLocationId;
  final ValueChanged<LocationModel> onLocationSelected;
  final bool isSidebar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final totalDistanceKm = MapUtils.calculateTotalDistanceKm(route.locations);

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: isSidebar
            ? null
            : const BorderRadius.vertical(top: Radius.circular(20)),
        border: isSidebar
            ? Border(right: BorderSide(color: colorScheme.outlineVariant))
            : null,
        boxShadow: isSidebar
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, -2),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isSidebar)
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(top: 10),
                decoration: BoxDecoration(
                  color: colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.alt_route_rounded,
                        color: colorScheme.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            route.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Route #${route.id} • Select a stop to inspect on map',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _SummaryChip(
                      icon: Icons.place_outlined,
                      label: '${route.locations.length} Stops',
                    ),
                    const SizedBox(width: 8),
                    _SummaryChip(
                      icon: Icons.straighten_rounded,
                      label: '${totalDistanceKm.toStringAsFixed(1)} km total',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 10, 14, 16),
              itemCount: route.locations.length,
              itemBuilder: (context, index) {
                final location = route.locations[index];
                final isLast = index == route.locations.length - 1;
                final segmentDistance = isLast
                    ? null
                    : MapUtils.calculateDistanceKm(
                        location,
                        route.locations[index + 1],
                      );

                return LocationCard(
                  location: location,
                  orderNumber: index + 1,
                  isFirst: index == 0,
                  isLast: isLast,
                  isSelected: location.id == selectedLocationId,
                  distanceToNextKm: segmentDistance,
                  onTap: () => onLocationSelected(location),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: colorScheme.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
