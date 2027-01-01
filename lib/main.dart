import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'screens/route_map_screen.dart';

void main() {
  runApp(const RouteVisualizerApp());
}

class RouteVisualizerApp extends StatelessWidget {
  const RouteVisualizerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Khulna City Tour - Route Visualization',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const RouteMapScreen(),
    );
  }
}
