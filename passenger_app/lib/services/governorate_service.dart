import 'dart:convert';
import 'package:http/http.dart' as http;
import 'location_service.dart';

class GovernorateService {
  Future<String> detect() async {
    final position = await LocationService().currentPosition();
    final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
      'format': 'jsonv2',
      'lat': '${position.latitude}',
      'lon': '${position.longitude}',
      'zoom': '5',
      'addressdetails': '1',
      'accept-language': 'en',
    });
    final response = await http.get(uri).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw StateError('Location lookup unavailable.');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final address = data['address'] as Map<String, dynamic>?;
    if (address == null || address['country_code'] != 'jo') {
      throw StateError('Could not identify a Jordanian governorate.');
    }
    final state = (address['state'] ?? '').toString().toLowerCase();
    const names = {
      'irbid': 'Irbid',
      'amman': 'Amman',
      'zarqa': 'Zarqa',
      'ajloun': 'Ajloun',
      'ajlun': 'Ajloun',
      'jerash': 'Jerash',
      'jarash': 'Jerash',
      'mafraq': 'Mafraq',
      'balqa': 'Balqa',
      'madaba': 'Madaba',
      'karak': 'Karak',
      'tafilah': 'Tafilah',
      'tafila': 'Tafilah',
      'maan': 'Maan',
      "ma'an": 'Maan',
      'aqaba': 'Aqaba'
    };
    for (final entry in names.entries) {
      if (state.contains(entry.key)) return entry.value;
    }
    throw StateError('Governorate could not be identified.');
  }
}
