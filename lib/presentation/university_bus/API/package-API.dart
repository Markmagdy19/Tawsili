import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Import for SharedPreferences
import '../../../app/constants.dart';

// Define the Package model based on your JSON structure
class Package {
  final int id;
  final String title;
  final int days;

  Package({required this.id, required this.title, required this.days});

  factory Package.fromJson(Map<String, dynamic> json) {
    return Package(
      id: json['id'] as int,
      title: json['title'] as String,
      days: json['days'] as int,
    );
  }
}

class PackagesApiResponse {
  final String message;
  final bool status;
  final List<Package> packages;

  PackagesApiResponse({required this.message, required this.status, required this.packages});

  factory PackagesApiResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;
    final packagesData = data['packages'] as List<dynamic>;
    final packages = packagesData.map((e) => Package.fromJson(e as Map<String, dynamic>)).toList();

    return PackagesApiResponse(
      message: json['message'] as String,
      status: json['status'] as bool,
      packages: packages,
    );
  }
}

class UniversityBusApiService {
  final Dio _dio = Dio();
  // IMPORTANT: Replace with your actual API base URL

  UniversityBusApiService() {
    _dio.options.baseUrl = Constants.baseUrl1;
    // You can add interceptors, headers, etc. here if needed
  }

  Future<String?> _getClientToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('client_token'); // Assuming 'client_token' is the key
  }

  Future<List<Package>> fetchPackages() async {
    try {
      final clientToken = await _getClientToken();

      if (clientToken == null) {
        throw Exception('Client token not found. Please log in.');
      }

      // Prepare headers
      final Map<String, dynamic> headers = {
        'Authorization': 'Bearer $clientToken',
        // Add your 10 other required headers here. For example:
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-Requested-With': 'XMLHttpRequest',
        // ... add the rest of your 7 headers
      };

      final response = await _dio.get(
        '${Constants.baseUrl1}/client/subscriptions/university/packages',
        options: Options(headers: headers), // Pass the headers with the request
      );

      if (response.statusCode == 200) {
        // It's good practice to check the type before casting, especially after an error
        if (response.data is Map<String, dynamic>) {
          final apiResponse = PackagesApiResponse.fromJson(response.data as Map<String, dynamic>);
          return apiResponse.packages;
        } else {
          // This else block handles cases where the API might return a String even on success
          // or an unexpected format. You might want to log response.data to see what it is.
          print('Unexpected response data type: ${response.data.runtimeType}');
          print('Response data: ${response.data}');
          throw Exception('Failed to load packages: Unexpected response format.');
        }
      } else {
        throw Exception('Failed to load packages: ${response.statusCode}');
      }
    } on DioException catch (e) {
      // Handle Dio errors (e.g., network issues, bad response)
      print('Dio error: ${e.message}');
      if (e.response != null) {
        print('Dio error response data: ${e.response?.data}');
        print('Dio error response headers: ${e.response?.headers}');
      }
      throw Exception('Failed to load packages: ${e.message}');
    } catch (e) {
      // Handle other potential errors
      print('Error fetching packages: $e');
      throw Exception('Failed to load packages: $e');
    }
  }
}