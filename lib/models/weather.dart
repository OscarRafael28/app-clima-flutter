class Weather {
  final String city;
  final double temp;
  final String description;
  final int humidity;
  final double windSpeed;
  final double pressure;

  Weather({
    required this.city,
    required this.temp,
    required this.description,
    required this.humidity,
    required this.windSpeed,
    required this.pressure,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      city: json['name'],
      temp: (json['main']['temp'] as num).toDouble(),
      description: json['weather'][0]['main'],
      humidity: json['main']['humidity'],
      windSpeed: (json['wind']['speed'] as num).toDouble(),
      pressure: (json['main']['pressure'] as num).toDouble(),
    );
  }
}

