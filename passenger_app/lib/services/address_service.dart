import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:maplibre_gl/maplibre_gl.dart';

class AddressResult {
  final String label;
  final LatLng point;
  const AddressResult(this.label, this.point);
}

class AddressService {
  // Development endpoint only. Explicit searches, not autocomplete.
  static const endpoint = String.fromEnvironment('GEOCODER_URL',
      defaultValue: 'https://nominatim.openstreetmap.org/search');
  static DateTime? _lastRequest;
  static final _cache = <String, List<AddressResult>>{};
  Future<List<AddressResult>> search(String query) async {
    final key = query.trim();
    if (_cache.containsKey(key)) return _cache[key]!;
    final now = DateTime.now();
    if (_lastRequest != null &&
        now.difference(_lastRequest!).inMilliseconds < 1100) {
      throw StateError('Please wait a moment before searching again.');
    }
    _lastRequest = now;
    final uri = Uri.parse(endpoint).replace(queryParameters: {
      'q': key,
      'format': 'jsonv2',
      'countrycodes': 'jo',
      'limit': '5',
      'accept-language': 'en,ar',
    });
    final response = await http.get(uri).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw StateError('Address service unavailable.');
    }
    final rows = jsonDecode(response.body) as List<dynamic>;
    final results = rows
        .map((row) => AddressResult(
            row['display_name'] as String,
            LatLng(double.parse(row['lat'].toString()),
                double.parse(row['lon'].toString()))))
        .toList();
    if (_cache.length >= 100) _cache.clear();
    _cache[key] = results;
    return results;
  }
}
