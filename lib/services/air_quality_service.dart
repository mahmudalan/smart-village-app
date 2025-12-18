import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:smart_city/widget/air_quality_model.dart';

class AirQualityService {
  static const url = 'https://api.openweathermap.org/data/2.5/air_pollution';
  final String apiKey;
  AirQualityService(this.apiKey);

  Future<AirQuality> getAirQualityByCoordinates(double latitude, double longitude) async {
    final response = await http.get(Uri.parse('$url?lat=$latitude&lon=$longitude&appid=$apiKey'));
    if (response.statusCode == 200) {
      return AirQuality.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load Air Quality data');
    }
  }
}