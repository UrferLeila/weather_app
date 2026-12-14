import 'package:flutter/material.dart';
import 'package:graphic/graphic.dart';
import 'package:weather_app/src/common_widgets/header.dart';
import 'package:weather_app/src/common_widgets/styled_text.dart';
import 'package:weather_app/src/constant/app_size.dart';
import 'package:weather_app/src/service/weather_service.dart';
import 'package:weather_app/src/theme/theme.dart';

class CombinedWeatherPoint {
  final DateTime dateTime;
  final String formattedTime;
  final String fullFormattedTime;
  final double temperature;
  final double humidity;

  CombinedWeatherPoint({
    required this.dateTime,
    required this.formattedTime,
    required this.fullFormattedTime,
    required this.temperature,
    required this.humidity,
  });
}

class History extends StatefulWidget {
  const History({super.key});

  @override
  State<History> createState() => _HistoryState();
}

class _HistoryState extends State<History> {
  final WeatherService _weatherService = WeatherService();
  late Future<List<CombinedWeatherPoint>> _weatherFuture;

  @override
  void initState() {
    super.initState();
    _weatherFuture = fetchCombinedWeatherData();
  }

  Future<void> _refreshData() async {
    setState(() {
      _weatherFuture = fetchCombinedWeatherData();
    });
    await _weatherFuture;
  }

  String _formatKey(DateTime dt) {
    return "${dt.year}-${dt.month.toString().padLeft(2, "0")}-${dt.day.toString().padLeft(2, "0")} "
        "${dt.hour.toString().padLeft(2, "0")}:${dt.minute.toString().padLeft(2, "0")}";
  }

  String _formatTimeOnly(DateTime dt) {
    return "${dt.hour.toString().padLeft(2, "0")}:${dt.minute.toString().padLeft(2, "0")}";
  }

  String _formatAxisDateTime(DateTime dt) {
    final day = dt.day.toString().padLeft(2, "0");
    final month = dt.month.toString().padLeft(2, "0");
    final hour = dt.hour.toString().padLeft(2, "0");
    final minute = dt.minute.toString().padLeft(2, "0");
    return "$day/$month $hour:$minute";
  }

  Future<List<CombinedWeatherPoint>> fetchCombinedWeatherData() async {
    final results = await Future.wait([
      _weatherService.fetchWeatherData("temperature"),
      _weatherService.fetchWeatherData("humidity"),
    ]);

    final tempList = results[0];
    final humList = results[1];

    final Map<String, double> tempMap = {
      for (final item in tempList) _formatKey(item.time): item.value,
    };

    final List<CombinedWeatherPoint> records = [];

    for (final item in humList) {
      final dt = item.time;
      final key = _formatKey(dt);
      final tempValue = tempMap[key];

      if (tempValue != null) {
        records.add(
          CombinedWeatherPoint(
            dateTime: dt,
            formattedTime: _formatTimeOnly(dt),
            fullFormattedTime: key,
            temperature: tempValue,
            humidity: item.value,
          ),
        );
      }
    }

    if (records.isEmpty) return [];

    records.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    final DateTime latestDate = records.last.dateTime;
    final DateTime cutoff = latestDate.subtract(const Duration(hours: 24));

    return records.where((record) => record.dateTime.isAfter(cutoff)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: Header(),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(Sizes.p16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                height: 320,
                padding: EdgeInsets.all(Sizes.p16),
                decoration: BoxDecoration(
                  color: AppColors.skyBlue,
                  borderRadius: BorderRadius.circular(Sizes.p36),
                ),
                child: Column(
                  children: [
                    Center(child: StyledTextSmall("Graphique du jour :")),
                    gapH12,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        _LegendItem(
                          color: AppColors.darkBlue,
                          label: "Température (°C)",
                        ),
                        SizedBox(width: 16),
                        _LegendItem(
                          color: AppColors.orange,
                          label: "Humidité (%)",
                        ),
                      ],
                    ),
                    gapH12,
                    Expanded(
                      child: FutureBuilder<List<CombinedWeatherPoint>>(
                        future: _weatherFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          if (snapshot.hasError) {
                            return Center(
                              child: Text(
                                "Erreur : ${snapshot.error}",
                                textAlign: TextAlign.center,
                              ),
                            );
                          }
                          final data = snapshot.data ?? [];
                          if (data.isEmpty) {
                            return const Center(
                              child: Text("Aucune donnée disponible"),
                            );
                          }

                          return Chart<CombinedWeatherPoint>(
                            data: data,
                            variables: {
                              "time": Variable(
                                accessor: (CombinedWeatherPoint record) =>
                                    record.dateTime,
                                scale: TimeScale(
                                  tickCount: 4,
                                  formatter: _formatAxisDateTime,
                                ),
                              ),
                              "temperature": Variable(
                                accessor: (CombinedWeatherPoint record) =>
                                    record.temperature,
                              ),
                              "humidity": Variable(
                                accessor: (CombinedWeatherPoint record) =>
                                    record.humidity,
                              ),
                            },
                            marks: [
                              LineMark(
                                position:
                                    Varset("time") * Varset("temperature"),
                                shape: ShapeEncode(
                                  value: BasicLineShape(smooth: true),
                                ),
                                color: ColorEncode(value: AppColors.darkBlue),
                                size: SizeEncode(value: 2.5),
                              ),
                              LineMark(
                                position: Varset("time") * Varset("humidity"),
                                shape: ShapeEncode(
                                  value: BasicLineShape(smooth: true),
                                ),
                                color: ColorEncode(value: AppColors.orange),
                                size: SizeEncode(value: 2.5),
                              ),
                            ],
                            axes: [
                              AxisGuide(
                                dim: Dim.x,
                                label: LabelStyle(
                                  textStyle: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 11,
                                  ),
                                  offset: const Offset(0, 10),
                                ),
                              ),
                              Defaults.verticalAxis,
                            ],
                            selections: {"tap": PointSelection(dim: Dim.x)},
                            tooltip: TooltipGuide(),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              gapH20,
              const Divider(thickness: 1, color: Colors.grey),
              gapH12,
              FutureBuilder<List<CombinedWeatherPoint>>(
                future: _weatherFuture,
                builder: (context, snapshot) {
                  final data = snapshot.data;
                  if (data == null || data.isEmpty) {
                    return const SizedBox.shrink();
                  }

                  final reversedData = data.reversed.toList();
                  final itemCount = reversedData.length > 10
                      ? 10
                      : reversedData.length;

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: itemCount,
                    itemBuilder: (context, index) {
                      final record = reversedData[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6.0),
                        child: StyledTextMedium(
                          "${record.fullFormattedTime} | ${record.temperature.toStringAsFixed(1)} °C | ${record.humidity.toStringAsFixed(0)}%",
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
