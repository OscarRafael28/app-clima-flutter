import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather.dart';
import '../models/forecast.dart';

class ApiService {
  final String apiKey = '23095388e6d2b354d74174cecf812290'; // <- Reemplaza con tu API key

  Future<Weather> getWeather(String city, {bool celsius = true}) async {
    final units = celsius ? 'metric' : 'imperial';
    final url =
        'https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=$units';
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      return Weather.fromJson(json.decode(response.body));
    } else {
      throw Exception('Error al obtener el clima');
    }
  }

  Future<List<Forecast>> getForecast(String city, {bool celsius = true}) async {
    final units = celsius ? 'metric' : 'imperial';
    final url =
        'https://api.openweathermap.org/data/2.5/forecast?q=$city&appid=$apiKey&units=$units';
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List list = data['list'];
      // Tomar pronóstico 5 días, 1 por día (cada 8 horas = 3 * 24 / 8)
      final forecastList = <Forecast>[];
      for (int i = 0; i < list.length; i += 8) {
        forecastList.add(Forecast.fromJson(list[i]));
      }
      return forecastList;
    } else {
      throw Exception('Error al obtener pronóstico');
    }
  }
}
