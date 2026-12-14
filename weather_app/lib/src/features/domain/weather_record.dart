class WeatherRecord {
  final DateTime time;
  final double value;
  final String? sensor;

  WeatherRecord({required this.time, required this.value, this.sensor});

  factory WeatherRecord.fromJson(Map<String, dynamic> json) {
    return WeatherRecord(
      time: DateTime.parse(json["time"] as String),
      value: (json["value"] as num).toDouble(),
      sensor: json["sensor"] as String?,
    );
  }
}
