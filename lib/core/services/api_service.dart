import 'package:dio/dio.dart';

class ApiService {
  final Dio dio = Dio();

  Future<List<dynamic>> getFlights() async {
    final response = await dio.get(
      'https://opensky-network.org/api/states/all',
    );

    return response.data['states'];
  }
}