import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:lottie/lottie.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:intl/intl.dart';
import 'dart:async';

class SensorData {
  final DateTime timestamp;
  final double temperature;
  final double humidity;
  final double airQuality;

  SensorData({
    required this.timestamp,
    required this.temperature,
    required this.humidity,
    required this.airQuality,
  });

  factory SensorData.fromMap(Map<dynamic, dynamic> map) {
    return SensorData(
      temperature: (map['temperature'] as num).toDouble(),
      humidity: (map['humidity'] as num).toDouble(),
      airQuality: map.containsKey('airQuality')
          ? (map['airQuality'] as num).toDouble()
          : 0.0,
      timestamp:
          DateFormat('yyyy-MM-dd HH:mm:ss').parse(map['timestamp'] as String),
    );
  }
}

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  final databaseRef = FirebaseDatabase.instance.ref('sensorData');
  List<SensorData> sensorDataList = [];
  List<SensorData> filteredDataList = [];
  bool isLoading = true;
  bool hasInitialData = true;
  String errorMessage = '';
  late StreamSubscription<DatabaseEvent> _subscription;

  @override
  void initState() {
    super.initState();
    fetchSensorData();
    _setupRealtimeUpdates();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  List<SensorData> _filterSignificantChanges(List<SensorData> originalData) {
    if (originalData.isEmpty) return [];

    const double tempHumidThreshold = 1; // 5% for temperature and humidity
    const double airQualityThreshold = 0.10; // 10% for air quality

    List<SensorData> filteredList = [];
    filteredList.add(originalData.first);

    SensorData lastSignificantTemp = originalData.first;
    SensorData lastSignificantHumidity = originalData.first;
    SensorData lastSignificantAirQuality = originalData.first;

    for (int i = 1; i < originalData.length; i++) {
      final currentData = originalData[i];

      final tempChange =
          (currentData.temperature - lastSignificantTemp.temperature).abs() /
              lastSignificantTemp.temperature;
      final humidityChange =
          (currentData.humidity - lastSignificantHumidity.humidity).abs() /
              lastSignificantHumidity.humidity;
      final airQualityChange = lastSignificantAirQuality.airQuality > 0
          ? (currentData.airQuality - lastSignificantAirQuality.airQuality)
                  .abs() /
              lastSignificantAirQuality.airQuality
          : 1.0; // If previous value was 0, treat as significant change

      if (tempChange >= tempHumidThreshold ||
          humidityChange >= tempHumidThreshold ||
          airQualityChange >= airQualityThreshold ||
          i == originalData.length - 1) {
        filteredList.add(currentData);

        if (tempChange >= tempHumidThreshold) {
          lastSignificantTemp = currentData;
        }

        if (humidityChange >= tempHumidThreshold) {
          lastSignificantHumidity = currentData;
        }

        if (airQualityChange >= airQualityThreshold) {
          lastSignificantAirQuality = currentData;
        }
      }
    }

    return filteredList;
  }

  Future<void> fetchSensorData() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = '';
      });

      final snapshot = await databaseRef.limitToLast(100).get();

      if (snapshot.exists) {
        final data = snapshot.value as Map<dynamic, dynamic>;
        final tempList = <SensorData>[];

        data.forEach((key, value) {
          try {
            tempList.add(SensorData.fromMap(value));
          } catch (e) {
            print('Error parsing data: $e');
          }
        });

        tempList.sort((a, b) => a.timestamp.compareTo(b.timestamp));

        final filtered = _filterSignificantChanges(tempList);

        setState(() {
          sensorDataList = tempList;
          filteredDataList = filtered;
          isLoading = false;
          hasInitialData = true;
        });
      } else {
        setState(() {
          errorMessage = 'No sensor data found';
          isLoading = false;
          hasInitialData = true;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error loading data: $e';
        isLoading = false;
        hasInitialData = true;
      });
      print('Error: $e');
    }
  }

  void _setupRealtimeUpdates() {
    _subscription = databaseRef.onValue.listen((event) {
      if (event.snapshot.value != null) {
        try {
          final data = event.snapshot.value as Map<dynamic, dynamic>;
          final tempList = <SensorData>[];

          data.forEach((key, value) {
            try {
              tempList.add(SensorData.fromMap(value));
            } catch (e) {
              print('Error parsing realtime data: $e');
            }
          });

          tempList.sort((a, b) => a.timestamp.compareTo(b.timestamp));

          final filtered = _filterSignificantChanges(tempList);

          setState(() {
            sensorDataList = tempList;
            filteredDataList = filtered;
            if (hasInitialData) {
              isLoading = false;
            }
          });
        } catch (e) {
          print('Error in realtime updates: $e');
        }
      }
    }, onError: (error) {
      print('Error in realtime updates: $error');
    });
  }

  @override
  Widget build(BuildContext context) {
    Color darkNavy = const Color(0xff212A3E);
    Color navy = const Color(0xff394867);
    Color grey = const Color(0xff9BA4B5);
    Color white = const Color(0xffF1F6F9);

    return Scaffold(
      backgroundColor: white,
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'STATISTICS',
          style: TextStyle(
            fontFamily: 'Louis',
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
        backgroundColor: white,
        leading: InkWell(
          onTap: () {
            Navigator.of(context).pop();
          },
          borderRadius: BorderRadius.circular(8),
          splashColor: grey.withOpacity(0.3),
          highlightColor: grey.withOpacity(0.1),
          child: Center(
            child: Image.asset(
              'lib/assets/left.png',
              color: navy,
              height: 20,
            ),
          ),
        ),
      ),
      body: isLoading
          ? Center(child: Lottie.asset('lib/assets/loading.json', height: 110))
          : errorMessage.isNotEmpty
              ? Center(child: Text(errorMessage))
              : sensorDataList.isEmpty
                  ? const Center(child: Text('No data available'))
                  : Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: ListView(
                        children: [
                          _buildSummaryCards(),
                          const SizedBox(height: 20),
                          _buildTemperatureChart(),
                          const SizedBox(height: 15),
                          _buildHumidityChart(),
                          const SizedBox(height: 15),
                          _buildAirQualityChart(),
                        ],
                      ),
                    ),
    );
  }

  Widget _buildSummaryCards() {
    if (sensorDataList.isEmpty) return const SizedBox.shrink();

    final latestData = sensorDataList.last;
    final minTemp = sensorDataList
        .map((e) => e.temperature)
        .reduce((a, b) => a < b ? a : b);
    final maxTemp = sensorDataList
        .map((e) => e.temperature)
        .reduce((a, b) => a > b ? a : b);
    final minHumidity =
        sensorDataList.map((e) => e.humidity).reduce((a, b) => a < b ? a : b);
    final maxHumidity =
        sensorDataList.map((e) => e.humidity).reduce((a, b) => a > b ? a : b);
    final minAirQuality =
        sensorDataList.map((e) => e.airQuality).reduce((a, b) => a < b ? a : b);
    final maxAirQuality =
        sensorDataList.map((e) => e.airQuality).reduce((a, b) => a > b ? a : b);

    return Column(
      children: [
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: _buildValueCard(
                title: 'Current Temperature',
                value: '${latestData.temperature.toStringAsFixed(1)} °C',
                icon: 'lib/assets/temp2.png',
                color: Colors.redAccent,
              ),
            ),
            Expanded(
              child: _buildValueCard(
                title: 'Current Humidity',
                value: '${latestData.humidity.toStringAsFixed(1)} %',
                icon: 'lib/assets/water.png',
                color: Colors.blueAccent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _buildValueCard(
          title: 'Air Quality Index',
          value: '${latestData.airQuality.toStringAsFixed(1)} PPM',
          icon: 'lib/assets/wind.png',
          color: Colors.green,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildMiniCard(
                title: 'Min\nTemp',
                value: '${minTemp.toStringAsFixed(1)} °C',
                color: Colors.blue.shade800,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildMiniCard(
                title: 'Max\nTemp',
                value: '${maxTemp.toStringAsFixed(1)} °C',
                color: Colors.red.shade800,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildMiniCard(
                title: 'Min\nHumid',
                value: '${minHumidity.toStringAsFixed(1)} %',
                color: Colors.cyan,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildMiniCard(
                title: 'Max\nHumid',
                value: '${maxHumidity.toStringAsFixed(1)} %',
                color: Colors.indigo,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildMiniCard(
                title: 'Min Air Quality (PPM)',
                value: minAirQuality.toStringAsFixed(1),
                color: Colors.teal,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildMiniCard(
                title: 'Max Air Quality (PPM)',
                value: maxAirQuality.toStringAsFixed(1),
                color: Colors.amber.shade700,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildValueCard({
    required String title,
    required String value,
    required String icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Image.asset(icon, color: color, height: 24),
            ],
          ),
          const SizedBox(
            height: 18,
          ),
          Text(
            title,
            style: TextStyle(
              fontFamily: 'Louis',
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Louis',
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniCard({
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.15),
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: 'Louis',
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Louis',
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTemperatureChart() {
    return Container(
      height: 300,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Temperature (°C)',
            style: TextStyle(
              fontFamily: 'Louis',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xff394867),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: SfCartesianChart(
              plotAreaBorderWidth: 0,
              primaryXAxis: DateTimeAxis(
                dateFormat: DateFormat('HH:mm'),
                intervalType: DateTimeIntervalType.hours,
                majorGridLines: const MajorGridLines(width: 0),
              ),
              primaryYAxis: const NumericAxis(
                labelFormat: '{value}°C',
                axisLine: AxisLine(width: 0),
                majorTickLines: MajorTickLines(size: 0),
                minimum: 0,
                maximum: 50,
                interval: 10,
              ),
              tooltipBehavior: TooltipBehavior(
                enable: true,
                format: 'Time: point.x\nTemp: point.y°C',
                duration: 3000,
              ),
              trackballBehavior: TrackballBehavior(
                enable: true,
                tooltipSettings: const InteractiveTooltip(
                  enable: true,
                  format: 'Time: point.x\nTemp: point.y°C',
                ),
                lineType: TrackballLineType.vertical,
                activationMode: ActivationMode.singleTap,
              ),
              zoomPanBehavior: ZoomPanBehavior(
                enablePinching: true,
                enablePanning: true,
                enableDoubleTapZooming: true,
                enableMouseWheelZooming: true,
                enableSelectionZooming: true,
                selectionRectBorderColor: Colors.red,
                selectionRectBorderWidth: 1,
                selectionRectColor: Colors.grey.withOpacity(0.3),
              ),
              crosshairBehavior: CrosshairBehavior(
                enable: true,
                lineType: CrosshairLineType.both,
                lineColor: Colors.grey,
              ),
              series: <CartesianSeries>[
                AreaSeries<SensorData, DateTime>(
                  dataSource: filteredDataList,
                  xValueMapper: (SensorData data, _) => data.timestamp,
                  yValueMapper: (SensorData data, _) => data.temperature,
                  name: 'Temperature',
                  borderColor: Colors.red,
                  borderWidth: 2,
                  animationDuration: 500,
                  enableTooltip: true,
                  gradient: LinearGradient(
                    colors: [
                      Colors.red.withOpacity(0.7),
                      Colors.red.withOpacity(0.3),
                      Colors.red.withOpacity(0.0),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                LineSeries<SensorData, DateTime>(
                  dataSource: filteredDataList,
                  xValueMapper: (SensorData data, _) => data.timestamp,
                  yValueMapper: (SensorData data, _) => data.temperature,
                  name: 'Temperature',
                  color: Colors.red,
                  width: 3,
                  markerSettings: const MarkerSettings(
                    isVisible: true,
                    height: 6,
                    width: 6,
                    borderWidth: 2,
                    borderColor: Colors.red,
                  ),
                  animationDuration: 500,
                  enableTooltip: true,
                ),
                LineSeries<SensorData, DateTime>(
                  dataSource: filteredDataList,
                  xValueMapper: (SensorData data, _) => data.timestamp,
                  yValueMapper: (SensorData data, _) =>
                      sensorDataList
                          .map((e) => e.temperature)
                          .reduce((a, b) => a + b) /
                      sensorDataList.length,
                  name: 'Average',
                  color: Colors.orange,
                  width: 2,
                  dashArray: const <double>[5, 5],
                  enableTooltip: true,
                ),
              ],
              legend: Legend(
                isVisible: true,
                position: LegendPosition.bottom,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHumidityChart() {
    return Container(
      height: 300,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Humidity (%)',
            style: TextStyle(
              fontFamily: 'Louis',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: const Color(0xff394867),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: SfCartesianChart(
              plotAreaBorderWidth: 0,
              primaryXAxis: DateTimeAxis(
                dateFormat: DateFormat('HH:mm'),
                intervalType: DateTimeIntervalType.hours,
                majorGridLines: const MajorGridLines(width: 0),
              ),
              primaryYAxis: NumericAxis(
                labelFormat: '{value}%',
                axisLine: const AxisLine(width: 0),
                majorTickLines: const MajorTickLines(size: 0),
                minimum: 0,
                maximum: 100,
                interval: 20,
              ),
              tooltipBehavior: TooltipBehavior(
                enable: true,
                format: 'Time: point.x\nHumidity: point.y%',
                duration: 3000,
              ),
              trackballBehavior: TrackballBehavior(
                enable: true,
                tooltipSettings: const InteractiveTooltip(
                  enable: true,
                  format: 'Time: point.x\nHumidity: point.y%',
                ),
                lineType: TrackballLineType.vertical,
                activationMode: ActivationMode.singleTap,
              ),
              zoomPanBehavior: ZoomPanBehavior(
                enablePinching: true,
                enablePanning: true,
                enableDoubleTapZooming: true,
                enableMouseWheelZooming: true,
                enableSelectionZooming: true,
                selectionRectBorderColor: Colors.blue,
                selectionRectBorderWidth: 1,
                selectionRectColor: Colors.grey.withOpacity(0.3),
              ),
              crosshairBehavior: CrosshairBehavior(
                enable: true,
                lineType: CrosshairLineType.both,
                lineColor: Colors.grey,
              ),
              series: <CartesianSeries>[
                AreaSeries<SensorData, DateTime>(
                  dataSource: filteredDataList,
                  xValueMapper: (SensorData data, _) => data.timestamp,
                  yValueMapper: (SensorData data, _) => data.humidity,
                  name: 'Humidity',
                  borderColor: Colors.blue,
                  borderWidth: 2,
                  animationDuration: 500,
                  enableTooltip: true,
                  gradient: LinearGradient(
                    colors: [
                      Colors.blue.withOpacity(0.7),
                      Colors.blue.withOpacity(0.3),
                      Colors.blue.withOpacity(0.0),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                LineSeries<SensorData, DateTime>(
                  dataSource: filteredDataList,
                  xValueMapper: (SensorData data, _) => data.timestamp,
                  yValueMapper: (SensorData data, _) => data.humidity,
                  name: 'Humidity',
                  color: Colors.blue,
                  width: 3,
                  markerSettings: const MarkerSettings(
                    isVisible: true,
                    height: 6,
                    width: 6,
                    borderWidth: 2,
                    borderColor: Colors.blue,
                  ),
                  animationDuration: 500,
                  enableTooltip: true,
                ),
                LineSeries<SensorData, DateTime>(
                  dataSource: filteredDataList,
                  xValueMapper: (SensorData data, _) => data.timestamp,
                  yValueMapper: (SensorData data, _) =>
                      sensorDataList
                          .map((e) => e.humidity)
                          .reduce((a, b) => a + b) /
                      sensorDataList.length,
                  name: 'Average',
                  color: Colors.purple,
                  width: 2,
                  dashArray: const <double>[5, 5],
                  enableTooltip: true,
                ),
              ],
              legend: Legend(
                isVisible: true,
                position: LegendPosition.bottom,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAirQualityChart() {
    return Container(
      height: 300,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Air Quality Index',
            style: TextStyle(
              fontFamily: 'Louis',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xff394867),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: SfCartesianChart(
              plotAreaBorderWidth: 0,
              primaryXAxis: DateTimeAxis(
                dateFormat: DateFormat('HH:mm'),
                intervalType: DateTimeIntervalType.hours,
                majorGridLines: const MajorGridLines(width: 0),
              ),
              primaryYAxis: const NumericAxis(
                axisLine: AxisLine(width: 0),
                majorTickLines: MajorTickLines(size: 0),
                minimum: 0,
                maximum: 500,
                interval: 100,
              ),
              tooltipBehavior: TooltipBehavior(
                enable: true,
                format: 'Time: point.x\nAQI: point.y',
                duration: 3000,
              ),
              trackballBehavior: TrackballBehavior(
                enable: true,
                tooltipSettings: const InteractiveTooltip(
                  enable: true,
                  format: 'Time: point.x\nAQI: point.y',
                ),
                lineType: TrackballLineType.vertical,
                activationMode: ActivationMode.singleTap,
              ),
              zoomPanBehavior: ZoomPanBehavior(
                enablePinching: true,
                enablePanning: true,
                enableDoubleTapZooming: true,
                enableMouseWheelZooming: true,
                enableSelectionZooming: true,
                selectionRectBorderColor: Colors.green,
                selectionRectBorderWidth: 1,
                selectionRectColor: Colors.grey.withOpacity(0.3),
              ),
              crosshairBehavior: CrosshairBehavior(
                enable: true,
                lineType: CrosshairLineType.both,
                lineColor: Colors.grey,
              ),
              series: <CartesianSeries>[
                AreaSeries<SensorData, DateTime>(
                  dataSource: filteredDataList,
                  xValueMapper: (SensorData data, _) => data.timestamp,
                  yValueMapper: (SensorData data, _) => data.airQuality,
                  name: 'Air Quality',
                  borderColor: Colors.green,
                  borderWidth: 2,
                  animationDuration: 500,
                  enableTooltip: true,
                  gradient: LinearGradient(
                    colors: [
                      Colors.green.withOpacity(0.7),
                      Colors.green.withOpacity(0.3),
                      Colors.green.withOpacity(0.0),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                LineSeries<SensorData, DateTime>(
                  dataSource: filteredDataList,
                  xValueMapper: (SensorData data, _) => data.timestamp,
                  yValueMapper: (SensorData data, _) => data.airQuality,
                  name: 'Air Quality',
                  color: Colors.green,
                  width: 3,
                  markerSettings: const MarkerSettings(
                    isVisible: true,
                    height: 6,
                    width: 6,
                    borderWidth: 2,
                    borderColor: Colors.green,
                  ),
                  animationDuration: 500,
                  enableTooltip: true,
                ),
                LineSeries<SensorData, DateTime>(
                  dataSource: filteredDataList,
                  xValueMapper: (SensorData data, _) => data.timestamp,
                  yValueMapper: (SensorData data, _) =>
                      sensorDataList
                          .map((e) => e.airQuality)
                          .reduce((a, b) => a + b) /
                      sensorDataList.length,
                  name: 'Average',
                  color: Colors.amber,
                  width: 2,
                  dashArray: const <double>[5, 5],
                  enableTooltip: true,
                ),
              ],
              legend: const Legend(
                isVisible: true,
                position: LegendPosition.bottom,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
