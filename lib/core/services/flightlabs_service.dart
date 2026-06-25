import 'package:dio/dio.dart';
import 'package:intl/intl.dart';

class FlightLabsService {
  final Dio dio = Dio();
  final String baseUrl = "https://aerodatabox.p.rapidapi.com";
  final String apiKey = "ceb0a11fcfmshad20a26f468d37ap179caajsnda0886cc0a4c";
  Future<Map<String, dynamic>?> getFlightByNumber(
      String flightNumber) async {
    try {
      final now = DateTime.now();

      final from = now.subtract(const Duration(days: 1));
      final to = now.add(const Duration(days: 7));

      final response = await dio.get(
        "$baseUrl/flights/number/$flightNumber/${from.toIso8601String()}/${to.toIso8601String()}",
        queryParameters: {
          "dateLocalRole": "Both",
        },
        options: Options(
          headers: {
            "X-RapidAPI-Key": apiKey,
            "X-RapidAPI-Host":
            "aerodatabox.p.rapidapi.com",
          },
        ),
      );

      final data = response.data;

      if (data is List && data.isNotEmpty) {
        return data.first;
      }

      return null;
    } catch (e) {
      print("Flight detail error: $e");
      return null;
    }
  }
  Future<List<dynamic>> getSchedules({bool showPast = false}) async {
    try {
      const String iataCode = "ADD";
      DateTime now = DateTime.now();

      String fromTime;
      String toTime;

      if (showPast) {
        // Past 6 hours until now
        fromTime = DateFormat("yyyy-MM-ddTHH:mm").format(now.subtract(const Duration(hours: 6)));
        toTime = DateFormat("yyyy-MM-ddTHH:mm").format(now);
      } else {
        // Now until next 12 hours
        fromTime = DateFormat("yyyy-MM-ddTHH:mm").format(now);
        toTime = DateFormat("yyyy-MM-ddTHH:mm").format(now.add(const Duration(hours: 12)));
      }

      final response = await dio.get(
        "$baseUrl/flights/airports/iata/$iataCode/$fromTime/$toTime",
        queryParameters: {"withCargo": "false", "withCheckIn": "false"},
        options: Options(
          headers: {
            "X-RapidAPI-Key": apiKey,
            "X-RapidAPI-Host": "aerodatabox.p.rapidapi.com",
          },
        ),
      );

      return response.data["departures"] ?? [];
    } catch (e) {
      print("API Error: $e");
      return [];
    }
  }
}