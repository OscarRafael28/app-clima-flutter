import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/weather.dart';
import '../models/forecast.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _cityController = TextEditingController();
  Weather? _weather;
  List<Forecast> _forecast = [];
  bool _loading = false;
  bool _celsius = true; // cambio de unidad

  void _getWeather() async {
    if (_cityController.text.isEmpty) return;
    setState(() => _loading = true);
    try {
      Weather weather = await ApiService()
          .getWeather(_cityController.text.trim(), celsius: _celsius);
      List<Forecast> forecast = await ApiService()
          .getForecast(_cityController.text.trim(), celsius: _celsius);
      setState(() {
        _weather = weather;
        _forecast = forecast;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ciudad no encontrada')));
    }
  }

  LinearGradient _getGradient(String description) {
    description = description.toLowerCase();
    if (description.contains('cloud')) {
      return const LinearGradient(
          colors: [Colors.grey, Colors.blueGrey],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight);
    } else if (description.contains('rain') || description.contains('drizzle')) {
      return const LinearGradient(
          colors: [Colors.indigo, Colors.blueGrey],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight);
    } else if (description.contains('sun') || description.contains('clear')) {
      return const LinearGradient(
          colors: [Colors.orangeAccent, Colors.yellowAccent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight);
    }
    return const LinearGradient(
        colors: [Colors.blueAccent, Colors.cyan],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(seconds: 1),
        decoration: BoxDecoration(
            gradient: _weather != null
                ? _getGradient(_weather!.description)
                : const LinearGradient(
                    colors: [Colors.blueAccent, Colors.cyan],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight)),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Buscador
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _cityController,
                        decoration: InputDecoration(
                          hintText: 'Ingrese ciudad',
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.3),
                          prefixIcon: const Icon(Icons.search, color: Colors.white),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(30),
                              borderSide: BorderSide.none),
                        ),
                        style: const TextStyle(color: Colors.white),
                        onSubmitted: (_) => _getWeather(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Switch(
                        value: _celsius,
                        activeColor: Colors.white,
                        onChanged: (val) {
                          setState(() {
                            _celsius = val;
                          });
                          if (_cityController.text.isNotEmpty) _getWeather();
                        }),
                  ],
                ),
                const SizedBox(height: 30),
                _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : _weather != null
                        ? Expanded(
                            child: Column(
                              children: [
                                // Tarjeta clima actual
                                Container(
                                  padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.3),
                                        blurRadius: 10,
                                        offset: const Offset(0, 5),
                                      )
                                    ],
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        _weather!.city,
                                        style: const TextStyle(
                                            fontSize: 28,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        '${_weather!.temp.toStringAsFixed(1)}° ${_celsius ? 'C' : 'F'}',
                                        style: const TextStyle(
                                            fontSize: 24, color: Colors.white70),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        _weather!.description,
                                        style: const TextStyle(
                                            fontSize: 20,
                                            fontStyle: FontStyle.italic,
                                            color: Colors.white70),
                                      ),
                                      const SizedBox(height: 15),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceAround,
                                        children: [
                                          _infoTile('Humedad', '${_weather!.humidity}%'),
                                          _infoTile('Viento', '${_weather!.windSpeed} m/s'),
                                          _infoTile('Presión', '${_weather!.pressure} hPa'),
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 20),
                                // Pronóstico 5 días
                                Expanded(
                                  child: ListView.builder(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: _forecast.length,
                                    itemBuilder: (context, index) {
                                      final day = _forecast[index];
                                      return Container(
                                        width: 100,
                                        margin: const EdgeInsets.symmetric(horizontal: 8),
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.3),
                                          borderRadius: BorderRadius.circular(15),
                                        ),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(day.day,
                                                style: const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold)),
                                            const SizedBox(height: 10),
                                            Text('${day.temp.toStringAsFixed(1)}°',
                                                style: const TextStyle(
                                                    color: Colors.white70)),
                                            const SizedBox(height: 5),
                                            Text(day.description,
                                                style: const TextStyle(
                                                    color: Colors.white70,
                                                    fontSize: 12)),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          )
                        : Expanded(
                            child: Center(
                              child: Text(
                                'Ingrese una ciudad para ver el clima',
                                style: TextStyle(
                                    color: Colors.white.withOpacity(0.9),
                                    fontSize: 18),
                              ),
                            ),
                          ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoTile(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14)),
        const SizedBox(height: 5),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
