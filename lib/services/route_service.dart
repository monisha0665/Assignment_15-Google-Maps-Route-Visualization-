import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/route_model.dart';

class RouteService {
  RouteService({AssetBundle? assetBundle})
    : _assetBundle = assetBundle ?? rootBundle;

  static const String defaultAssetPath = 'assets/data/locations.json';

  final AssetBundle _assetBundle;

  Future<RouteModel> loadRoute({String assetPath = defaultAssetPath}) async {
    final jsonString = await _assetBundle.loadString(assetPath);
    final decoded = jsonDecode(jsonString) as Map<String, dynamic>;
    return RouteModel.fromRootJson(decoded);
  }
}
