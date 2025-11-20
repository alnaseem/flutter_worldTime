import 'package:http/http.dart';
import 'dart:convert';
import 'package:intl/intl.dart';
//import 'package:dio/dio.dart';

class WorldTime {
  String location; // location name for UI
  String?
      time; // the time in that location (nullable since it will be set later)
  String flag; // url to an asset flag icon
  String url; // location url for api endpoint
  bool?
      isDaytime; // true or false if daytime or not (nullable since it will be set later)

  WorldTime({required this.location, required this.flag, required this.url});

  Future<void> getTime() async {
    //final dio = Dio();

    try {
      // Make the request
      // final response =
      //     await dio.get(('http://worldtimeapi.org/api/timezone/$url'));
      Response response = await get(
          Uri.parse('http://worldtimeapi.org/api/timezone/$url'),
          headers: {
            'Connection': 'keep-alive',
          }).timeout(const Duration(seconds: 30));
      //         .timeout(
      //   Duration(seconds: 5),
      //   onTimeout: () {
      //     // Handle timeout here
      //     print('Request timeout');
      //     return Response('Request timeout', 408);
      //   },
      // );

      if (response.statusCode == 200) {
        Map data = jsonDecode(response.body);

        // Extract datetime and offset
        String datetime = data['datetime'];
        String offset = data['utc_offset'].substring(1, 3);

        // Create DateTime object
        DateTime now = DateTime.parse(datetime);
        now = now.add(Duration(hours: int.parse(offset)));

        // Set the time property
        isDaytime = now.hour > 6 && now.hour < 20; // true if daytime
        time = DateFormat.jm().format(now);
      } else {
        throw Exception(
            'Failed to load time data. HTTP status: ${response.statusCode}');
      }
    } catch (e) {
      print('Caught error: $e');
      isDaytime = false; // Default to false in case of an error
      time = 'Could not get time data';
    }
  }
}
