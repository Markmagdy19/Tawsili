import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../app/constants.dart';
import 'models.dart';

class ApiServicesUniBus {
  final Dio _dio = Dio(
    BaseOptions(
      followRedirects: true,
      maxRedirects: 5,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Accept-language': 'en'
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

  static const String _tokenKey = 'client_token';

  ApiServicesUniBus() {
    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        error: true,
        request: true,
        requestHeader: true,
        responseHeader: true,
      ),
    );
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<List<String>> fetchAvailableTimes(String routeId, String day) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    final String availableTimesEndpoint =
        '${Constants.baseUrl1}/client/subscriptions/university/routes/$routeId?days[]=$day';

    try {
      final response = await _dio.get(
        availableTimesEndpoint,
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = response.data;
        if (responseData['status'] == true && responseData['data'] != null) {
          final List<dynamic>? times =
          responseData['data']['route']['schedule'][day];
          if (times != null && times.isNotEmpty) {
            return List<String>.from(times);
          }
        }
        return [];
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'API error: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      print(
          'DioError: Server responded with status ${e.response?.statusCode} and data: ${e.response?.data}');
      return [];
    } catch (e) {
      print('An unexpected error occurred: $e');
      return [];
    }
  }

  // This is now the primary function to get all upcoming rides for a subscription.
  // It returns a list of ride objects (as Maps) to handle multiple rides.
  Future<List<Map<String, dynamic>>> fetchUpcomingRides(
      String subscriptionId) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    final now = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);
    final String upcomingRidesEndpoint =
        '${Constants.baseUrl1}/client/subscriptions/university/rides/$subscriptionId/upcoming?current_date=$formattedDate';

    try {
      final response = await _dio.get(
        upcomingRidesEndpoint,
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = response.data;
        // Check for a success status and presence of data
        if (responseData['status'] == true && responseData['data'] != null) {
          final List<dynamic>? rides = responseData['data']['upcoming_rides'];
          if (rides != null && rides.isNotEmpty) {
            return List<Map<String, dynamic>>.from(rides);
          }
        }
        // Return an empty list if status is false or no rides are found
        return [];
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'API error: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      print(
          'DioError: Server responded with status ${e.response?.statusCode} and data: ${e.response?.data}');
      return []; // Return an empty list on error
    } catch (e) {
      print('An unexpected error occurred: $e');
      return []; // Return an empty list for any other exception
    }
  }

  // Renamed parameter from ID to rideId for clarity.
  Future<bool> cancelUniBusUpcomingRide(String rideId) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }
    try {
      final response = await _dio.post(
        '${Constants.baseUrl1}/client/subscriptions/university/rides/$rideId/cancel',
        data: {'subscription_ID': rideId},
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );
      return response.statusCode == 200;
    } on DioException catch (e) {
      print('DioError: Server responded with status ${e.response?.statusCode}');
      throw Exception('Server error: ${e.response?.statusCode}');
    } catch (e) {
      print('An unexpected error occurred: $e');
      throw Exception('Failed to cancel subscription');
    }
  }

  Future<void> rescheduleRide(String rideId, String time) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }
    try {
      await _dio.post(
        '${Constants.baseUrl1}/client/subscriptions/university/rides/$rideId/reschedule',
        data: {'pick_up_time': time},
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
    } on DioException catch (e) {
      if (e.response?.data?['message'] != null) {
        throw Exception(e.response!.data['message']);
      } else {
        throw Exception('Failed to reschedule ride: ${e.message}');
      }
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }
}

class FetchUniBusApiServiceDetails {
  final Dio _dio = Dio(
    BaseOptions(
      followRedirects: true,
      maxRedirects: 5,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Accept-language': 'en'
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

  static const String _tokenKey = 'client_token';

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<UniSubscription> fetchSubscriptionDetails(String universityId) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }
    try {
      final response = await _dio.get(
        '${Constants.baseUrl1}/client/subscriptions/university/$universityId',
        options: Options(
          headers: {'Authorization': 'Bearer $token', 'Accept-language': 'en'},
        ),
      );

      if (response.statusCode == 200) {
        final jsonResponse = response.data;
        if (jsonResponse['data'] != null) {
          return UniSubscription.fromJson(jsonResponse['data']);
        } else {
          throw Exception('Subscription data is null.');
        }
      } else {
        throw Exception(
            'Failed to load subscription details: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load subscription details: $e');
    }
  }

  Future<void> cancelSubscription(String subscriptionId) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }
    try {
      final response = await _dio.post(
        '${Constants.baseUrl1}/client/subscriptions/university/$subscriptionId/cancel',
        options: Options(
          headers: {'Authorization': 'Bearer $token', 'Accept-language': 'en'},
        ),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to cancel subscription: ${response.statusCode}');
      }
      print('Subscription with ID $subscriptionId cancelled successfully.');
    } catch (e) {
      throw Exception('Failed to cancel subscription: $e');
    }
  }
}
