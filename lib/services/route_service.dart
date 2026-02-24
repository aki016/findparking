import 'package:http/http.dart' as http;
import 'dart:convert';

class RouteService {
  static const _base = 'https://router.project-osrm.org/route/v1/driving';

  /// Returns list of [lng, lat] pairs for the route polyline, or null on error.
  static Future<List<List<double>>?> getDrivingRoute(
    double startLat,
    double startLng,
    double endLat,
    double endLng,
  ) async {
    final url = '$_base/$startLng,$startLat;$endLng,$endLat?overview=full&geometries=geojson';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode != 200) return null;
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (data['code'] != 'Ok') return null;
    final routes = data['routes'] as List;
    if (routes.isEmpty) return null;
    final geometry = (routes.first as Map<String, dynamic>)['geometry'] as Map<String, dynamic>;
    final coords = geometry['coordinates'] as List;
    return coords.map((e) => (e as List).map((v) => (v as num).toDouble()).toList()).toList();
  }

  /// Returns (distanceMeters, durationSeconds) or null.
  static Future<({double distance, double duration})?> getRouteSummary(
    double startLat,
    double startLng,
    double endLat,
    double endLng,
  ) async {
    final url = '$_base/$startLng,$startLat;$endLng,$endLat?overview=false';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode != 200) return null;
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (data['code'] != 'Ok') return null;
    final routes = data['routes'] as List;
    if (routes.isEmpty) return null;
    final r = routes.first as Map<String, dynamic>;
    return (distance: (r['distance'] as num).toDouble(), duration: (r['duration'] as num).toDouble());
  }
}
