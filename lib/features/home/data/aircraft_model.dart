class AircraftModel {
  final double heading;
  final String callsign;
  final double longitude;
  final double latitude;
  final double altitude;
  final double velocity;


  AircraftModel({
    required this.heading,
    required this.callsign,
    required this.longitude,
    required this.latitude,
    required this.altitude,
    required this.velocity,
  });

  factory AircraftModel.fromJson(List data) {
    return AircraftModel(
      heading: (data[10] ?? 0).toDouble(),
      callsign: data[1] ?? 'Unknown',

      longitude:
      (data[5] ?? 0).toDouble(),

      latitude:
      (data[6] ?? 0).toDouble(),

      altitude:
      (data[7] ?? 0).toDouble(),

      velocity:
      (data[9] ?? 0).toDouble(),
    );
  }
}