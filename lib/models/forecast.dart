class Forecast {
  final String day;
  final double temp;
  final String description;

  Forecast({required this.day, required this.temp, required this.description});

  factory Forecast.fromJson(Map<String, dynamic> json) {
    final dt = DateTime.fromMillisecondsSinceEpoch(json['dt'] * 1000);
    return Forecast(
      day: '${dt.day}/${dt.month}',
      temp: (json['main']['temp'] as num).toDouble(),
      description: json['weather'][0]['main'],
    );
  }
}
