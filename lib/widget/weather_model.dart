class Weather {
  final String cityName;
  final double temperature;
  final String mainCondition;
  final double feelslike;
  final int pressure;
  final double windSpeed;
  final int humidity;

  Weather({
    required this.cityName,
    required this.temperature,
    required this.mainCondition,
    required this.feelslike,
    required this.pressure,
    required this.windSpeed,
    required this.humidity,

  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      cityName: json['name'],
      temperature: json['main']['temp'].toDouble(),
      feelslike: json['main']['feels_like'].toDouble(),
      mainCondition: json['weather'][0]['main'],
      pressure: json['main']['pressure'],
      windSpeed: json['wind']['speed'].toDouble(),
      humidity: json['main']['humidity'],
    );
  }
}