import 'dart:convert';
import 'package:http/http.dart' as http;

class GeocodingService {
  static const _base = 'https://nominatim.openstreetmap.org';

  static Future<({double lat, double lng})?> search(String query) async {
    if (query.trim().isEmpty) return null;
    final uri = Uri.parse(
      '$_base/search?format=json&q=${Uri.encodeComponent(query)}&limit=1',
    );
    final response = await http.get(
      uri,
      headers: {'User-Agent': 'ParkFindFlutter/1.0'},
    );
    if (response.statusCode != 200) return null;
    final list = jsonDecode(response.body) as List;
    if (list.isEmpty) return null;
    final item = list.first as Map<String, dynamic>;
    final lat = _toDouble(item['lat']);
    final lon = _toDouble(item['lon']);
    if (lat == null || lon == null) return null;
    return (lat: lat, lng: lon);
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
}
