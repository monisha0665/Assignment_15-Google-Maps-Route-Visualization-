import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapActionButtons extends StatelessWidget {
  const MapActionButtons({
    super.key,
    required this.mapType,
    required this.onShowCompleteRoute,
    required this.onResetCamera,
    required this.onToggleMapType,
  });

  final MapType mapType;
  final VoidCallback onShowCompleteRoute;
  final VoidCallback onResetCamera;
  final VoidCallback onToggleMapType;

  String get _mapTypeLabel {
    return switch (mapType) {
      MapType.satellite => 'Satellite',
      MapType.terrain => 'Terrain',
      MapType.hybrid => 'Hybrid',
      _ => 'Map',
    };
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _MapControlButton(
          icon: Icons.route_rounded,
          label: 'Complete Route',
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          onPressed: onShowCompleteRoute,
        ),
        const SizedBox(height: 8),
        _MapControlButton(
          icon: Icons.restart_alt_rounded,
          label: 'Reset Camera',
          backgroundColor: colorScheme.surface,
          foregroundColor: colorScheme.onSurface,
          onPressed: onResetCamera,
        ),
        const SizedBox(height: 8),
        _MapControlButton(
          icon: Icons.layers_outlined,
          label: _mapTypeLabel,
          backgroundColor: colorScheme.surface,
          foregroundColor: colorScheme.onSurface,
          onPressed: onToggleMapType,
        ),
      ],
    );
  }
}

class _MapControlButton extends StatelessWidget {
  const _MapControlButton({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      elevation: 3,
      shadowColor: Colors.black26,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: foregroundColor),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: foregroundColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
