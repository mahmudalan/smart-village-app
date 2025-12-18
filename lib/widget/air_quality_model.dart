class AirQuality {
  final double carbon;
  final double nitrogenMonoxide;
  final double nitrogenDioxide;
  final double ozon;
  final double amonia;
  final double sulfurDioxide;

  AirQuality({
    required this.carbon,
    required this.nitrogenMonoxide,
    required this.nitrogenDioxide,
    required this.amonia,
    required this.ozon,
    required this.sulfurDioxide
});

  factory AirQuality.fromJson(Map<String, dynamic> json) {
    final components = json['list'][0]['components'];
    return AirQuality(
        carbon: components['co'].toDouble(),
        nitrogenMonoxide: components['no'].toDouble(),
        nitrogenDioxide: components['no2'].toDouble(),
        amonia: components['nh3'].toDouble(),
        ozon: components['o3'].toDouble(),
        sulfurDioxide: components['so2'].toDouble()
    );
  }
}

