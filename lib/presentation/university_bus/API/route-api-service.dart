import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../app/constants.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../../resources/language/language_notifier.dart';




class Point {
  final int id;
  final String address;
  final double lng;
  final double lat;
  final int duration;

  Point({
    required this.id,
    required this.address,
    required this.lng,
    required this.lat,
    required this.duration,
  });

  factory Point.fromJson(Map<String, dynamic> json) {
    return Point(
      id: json['id'] as int,
      address: json['address'] as String,
      lng: json['lng'] as double,
      lat: json['lat'] as double,
      duration: json['duration'] as int,
    );
  }
}

class Schedule {
  final List<String> sunday;
  final List<String> monday;
  final List<String> tuesday;
  final List<String> wednesday;
  final List<String> thursday;
  final List<String> friday;
  final List<String> saturday;

  Schedule({
    required this.sunday,
    required this.monday,
    required this.tuesday,
    required this.wednesday,
    required this.thursday,
    required this.friday,
    required this.saturday,
  });

  factory Schedule.fromJson(Map<String, dynamic> json) {
    return Schedule(
      sunday: (json['sunday'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      monday: (json['monday'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      tuesday: (json['tuesday'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      wednesday: (json['wednesday'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      thursday: (json['thursday'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      friday: (json['friday'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      saturday: (json['saturday'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
    );
  }
}

class Routes {
  final int id;
  final String name;
  final Schedule schedule;
  final List<Point> points;
  final Point? suggestedPickUp;
  final Point? suggestedDropOff;
  final List<dynamic> standardTimes;

  Routes({
    required this.id,
    required this.name,
    required this.schedule,
    required this.points,
    this.suggestedPickUp,
    this.suggestedDropOff,
    required this.standardTimes,
  });

  factory Routes.fromJson(Map<String, dynamic> json) {
    return Routes(
      id: json['id'] as int,
      name: json['name'] as String,
      schedule: Schedule.fromJson(json['schedule'] as Map<String, dynamic>),
      points: (json['points'] as List<dynamic>)
          .map((e) => Point.fromJson(e as Map<String, dynamic>))
          .toList(),
      suggestedPickUp: json['suggested_pick_up'] != null
          ? Point.fromJson(json['suggested_pick_up'] as Map<String, dynamic>)
          : null,
      suggestedDropOff: json['suggested_drop_off'] != null
          ? Point.fromJson(json['suggested_drop_off'] as Map<String, dynamic>)
          : null,
      standardTimes: json['standard_times'] as List<dynamic>? ?? [],
    );
  }
}

class RoutesApiResponse {
  final String message;
  final bool status;
  final List<Routes> departureRoutes;
  final List<Routes> returnRoutes;

  RoutesApiResponse({
    required this.message,
    required this.status,
    required this.departureRoutes,
    required this.returnRoutes,
  });

  factory RoutesApiResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;
    final routesData = data['routes'] as Map<String, dynamic>;

    final departureList = routesData['departure'] as List<dynamic>;
    final departureRoutes = departureList.map((e) => Routes.fromJson(e as Map<String, dynamic>)).toList();

    final returnList = routesData['return'] as List<dynamic>;
    final returnRoutes = returnList.map((e) => Routes.fromJson(e as Map<String, dynamic>)).toList();

    return RoutesApiResponse(
      message: json['message'] as String,
      status: json['status'] as bool,
      departureRoutes: departureRoutes,
      returnRoutes: returnRoutes,
    );
  }
}

class RouteApiService {
  final Ref _ref;

  final Dio _dio = Dio(
    BaseOptions(
      followRedirects: true,
      maxRedirects: 5,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  )..interceptors.add(PrettyDioLogger(
    requestHeader: true,
    requestBody: true,
    responseBody: true,
    responseHeader: false,
    error: true,
    compact: true,
    maxWidth: 90,
  ));

  RouteApiService(this._ref) {
    _dio.options.baseUrl = Constants.baseUrl1;
  }

  Future<String?> _getClientToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('client_token');
  }

  Future<RoutesApiResponse> fetchUniversityRoutes({
    required double pickUpLat,
    required double pickUpLng,
    required double dropOffLat,
    required double dropOffLng,
    required List<String> days,
  }) async {
    try {
      final locale = _ref.read(localeProvider);
      final languageCode = locale.languageCode;

      final clientToken = await _getClientToken();

      if (clientToken == null) {
        throw Exception('Client token not found. Please log in.');
      }

      final Map<String, dynamic> headers = {
        'Authorization': 'Bearer $clientToken',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-Requested-With': 'XMLHttpRequest',
        'Accept-Language': languageCode,

      };

      final Map<String, dynamic> queryParameters = {
        'pick_up_lat': pickUpLat,
        'pick_up_lng': pickUpLng,
        'drop_off_lat': dropOffLat,
        'drop_off_lng': dropOffLng,
        'days[]': days,
      };

      final response = await _dio.get(
        '${Constants.baseUrl1}/client/subscriptions/university/routes/find',
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );

      if (response.statusCode == 200) {
        if (response.data is Map<String, dynamic>) {
          return RoutesApiResponse.fromJson(response.data as Map<String, dynamic>);
        } else {
          throw Exception('Failed to load routes: Unexpected response format.');
        }
      } else {
        throw Exception('Failed to load routes: ${response.statusCode}');
      }
    } on DioException catch (e) {
      print('Dio error: ${e.message}');
      throw Exception('Failed to load routes: ${e.message}');
    } catch (e) {
      print('Error fetching routes: $e');
      throw Exception('Failed to load routes: $e');
    }
  }
}
final routeApiServiceProvider = Provider<RouteApiService>((ref) {
  return RouteApiService(ref);
});