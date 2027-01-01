import 'location_model.dart';

class RouteModel {
  const RouteModel({
    required this.id,
    required this.name,
    required this.locations,
  });

  final int id;
  final String name;
  final List<LocationModel> locations;

  factory RouteModel.fromJson(Map<String, dynamic> json) {
    final rawLocations = json['locations'] as List<dynamic>? ?? const [];
    return RouteModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      locations: rawLocations
          .map(
            (item) => LocationModel.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }

  factory RouteModel.fromRootJson(Map<String, dynamic> rootJson) {
    final routeJson = rootJson['route'] as Map<String, dynamic>;
    return RouteModel.fromJson(routeJson);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'locations': locations.map((location) => location.toJson()).toList(),
    };
  }
}
