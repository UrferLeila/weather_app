import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:weather_app/src/common_widgets/header.dart';
import 'package:weather_app/src/common_widgets/styled_text.dart';
import 'package:weather_app/src/constant/app_size.dart';
import 'package:weather_app/src/theme/theme.dart';

class LatestWeatherData {
  final String dateStr;
  final String timeStr;
  final double temperature;
  final double humidity;

  LatestWeatherData({
    required this.dateStr,
    required this.timeStr,
    required this.temperature,
    required this.humidity,
  });
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  late Future<LatestWeatherData> _latestDataFuture;

  @override
  void initState() {
    super.initState();
    _latestDataFuture = fetchLatestWeatherData();
  }

  Future<LatestWeatherData> fetchLatestWeatherData() async {
    final tempResponse = await http.get(
      Uri.parse("https://localhost:7027/api/meteo/temperature"),
    );
    final humidityResponse = await http.get(
      Uri.parse("https://localhost:7027/api/meteo/humidity"),
    );

    if (tempResponse.statusCode == 200 && humidityResponse.statusCode == 200) {
      List<dynamic> tempBody = jsonDecode(tempResponse.body);
      List<dynamic> humBody = jsonDecode(humidityResponse.body);

      if (tempBody.isEmpty || humBody.isEmpty) {
        throw Exception("Aucune donnée disponible");
      }

      tempBody.sort(
        (a, b) =>
            DateTime.parse(a['time']).compareTo(DateTime.parse(b['time'])),
      );
      humBody.sort(
        (a, b) =>
            DateTime.parse(a['time']).compareTo(DateTime.parse(b['time'])),
      );

      final latestTempItem = tempBody.last;
      final latestHumItem = humBody.last;

      DateTime dt = DateTime.parse(latestTempItem['time']);

      String year = dt.year.toString().padLeft(4, '0');
      String month = dt.month.toString().padLeft(2, '0');
      String day = dt.day.toString().padLeft(2, '0');
      String hour = dt.hour.toString().padLeft(2, '0');
      String minute = dt.minute.toString().padLeft(2, '0');

      String formattedDate = "$year-$month-$day $hour:$minute";
      String formattedTime = "$hour:$minute";

      return LatestWeatherData(
        dateStr: formattedDate,
        timeStr: formattedTime,
        temperature: (latestTempItem['value'] as num).toDouble(),
        humidity: (latestHumItem['value'] as num).toDouble(),
      );
    } else {
      throw Exception("Erreur lors du chargement des données météo");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Header(),
      body: FutureBuilder<LatestWeatherData>(
        future: _latestDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Erreur : ${snapshot.error}"));
          } else if (!snapshot.hasData) {
            return const Center(child: Text("Aucune donnée"));
          }

          final data = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              Sizes.p16,
              Sizes.p24,
              Sizes.p16,
              Sizes.p16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    vertical: Sizes.p16,
                    horizontal: Sizes.p20,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.skyBlue,
                    borderRadius: BorderRadius.circular(Sizes.p24),
                  ),
                  child: Column(
                    children: [
                      const StyledText("Dernier relevé"),
                      gapH4,
                      StyledTextGrey(data.dateStr),
                    ],
                  ),
                ),
                gapH16,
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(Sizes.p24),
                  decoration: BoxDecoration(
                    color: AppColors.skyBlue,
                    borderRadius: BorderRadius.circular(Sizes.p28),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          StyledTitleMedium(
                            "${data.temperature.toStringAsFixed(1)} °C",
                          ),
                          gapH4,
                          const StyledTextMedium("Température extérieure"),
                        ],
                      ),
                      const Icon(
                        Icons.sunny,
                        size: 56,
                        color: AppColors.orange,
                      ),
                    ],
                  ),
                ),
                gapH16,
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    vertical: Sizes.p24,
                    horizontal: Sizes.p20,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.orange,
                    borderRadius: BorderRadius.circular(Sizes.p28),
                  ),
                  child: Column(
                    children: [
                      StyledTitleMedium("${data.humidity.toStringAsFixed(0)}%"),
                      gapH4,
                      const StyledTextMedium("Humidité"),
                    ],
                  ),
                ),
                gapH16,
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          vertical: Sizes.p24,
                          horizontal: Sizes.p12,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.skyBlue,
                          borderRadius: BorderRadius.circular(Sizes.p28),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const StyledTextMedium("Précipitations"),
                            gapH8,
                            const StyledTitleSmall("0.0 mm"),
                          ],
                        ),
                      ),
                    ),
                    gapW16,
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          vertical: Sizes.p24,
                          horizontal: Sizes.p12,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.orange,
                          borderRadius: BorderRadius.circular(Sizes.p28),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const StyledTextMedium("Vent"),
                            gapH8,
                            const StyledTitleSmall("12 km/h"),
                            gapH4,
                            const StyledTextGrey("NE"),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                gapH24,
                StyledTextGreyMedium(
                  "Dernier message MQTT reçu à ${data.timeStr}",
                ),
                gapH16,
              ],
            ),
          );
        },
      ),
    );
  }
}
