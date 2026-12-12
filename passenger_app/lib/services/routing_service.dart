import 'dart:convert';
import 'fare_service.dart';
import 'package:http/http.dart' as http;
import 'package:maplibre_gl/maplibre_gl.dart';

class RouteQuote {
  final double km, minutes;
  final List<LatLng> points;
  const RouteQuote(this.km, this.minutes, this.points);
  // Estimate excludes waiting; actual waiting is not tracked yet.
  double get fare => FareService.calculateFare(distanceKm: km);
}

class RoutingService {
  static const base = String.fromEnvironment('OSRM_URL',
      defaultValue: 'https://router.project-osrm.org');
  Future<RouteQuote> quote(LatLng from, LatLng to) async {
    final coordinates =
        '${from.longitude},${from.latitude};${to.longitude},${to.latitude}';
    final uri = Uri.parse('$base/route/v1/driving/$coordinates').replace(
        queryParameters: {'overview': 'full', 'geometries': 'geojson'});
    final response = await http.get(uri).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) throw StateError('Routing unavailable');
    final data = jsonDecode(response.body);
    if (data['code'] != 'Ok' || (data['routes'] as List).isEmpty) {
      throw StateError('No driving route');
    }
    final route = data['routes'][0];
    final points = (route['geometry']['coordinates'] as List)
        .map((p) => LatLng((p[1] as num).toDouble(), (p[0] as num).toDouble()))
        .toList();
    return RouteQuote((route['distance'] as num).toDouble() / 1000,
        (route['duration'] as num).toDouble() / 60, points);
  }
}
