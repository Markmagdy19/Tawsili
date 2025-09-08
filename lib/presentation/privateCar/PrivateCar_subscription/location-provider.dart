import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../app/constants.dart';
import '../../resources/language/language_notifier.dart';


enum LocationType { pickUp, dropOff }

class LocationState {
  final String? selectedPickUpAddress;
  final double selectedPickUpLat;
  final double selectedPickUpLng;
  final String? selectedPickUpTitle;
  final String? selectedDropOffAddress;
  final double selectedDropOffLat;
  final double selectedDropOffLng;
  final String? selectedDropOffTitle;
  final String? selectedPickUpID; // Added selectedPickUpID
  final String? selectedDropOffID; // Added selectedDropOffID
  final LocationType? currentLocationTypeBeingSet;

  LocationState({
    this.selectedPickUpAddress,
    this.selectedPickUpLat = 0.0,
    this.selectedPickUpLng = 0.0,
    this.selectedPickUpTitle,
    this.selectedDropOffAddress,
    this.selectedDropOffLat = 0.0,
    this.selectedDropOffLng = 0.0,
    this.selectedDropOffTitle,
    this.selectedPickUpID, // Updated constructor
    this.selectedDropOffID, // Updated constructor
    this.currentLocationTypeBeingSet,
  });

  LocationState copyWith({
    String? selectedPickUpAddress,
    double? selectedPickUpLat,
    double? selectedPickUpLng,
    String? selectedPickUpTitle,
    String? selectedDropOffAddress,
    double? selectedDropOffLat,
    double? selectedDropOffLng,
    String? selectedDropOffTitle,
    String? selectedPickUpID, // Updated copyWith
    String? selectedDropOffID, // Updated copyWith
    LocationType? currentLocationTypeBeingSet,
  }) {
    return LocationState(
      selectedPickUpAddress:
      selectedPickUpAddress ?? this.selectedPickUpAddress,
      selectedPickUpLat: selectedPickUpLat ?? this.selectedPickUpLat,
      selectedPickUpLng: selectedPickUpLng ?? this.selectedPickUpLng,
      selectedPickUpTitle: selectedPickUpTitle ?? this.selectedPickUpTitle,
      selectedDropOffAddress:
      selectedDropOffAddress ?? this.selectedDropOffAddress,
      selectedDropOffLat: selectedDropOffLat ?? this.selectedDropOffLat,
      selectedDropOffLng: selectedDropOffLng ?? this.selectedDropOffLng,
      selectedDropOffTitle: selectedDropOffTitle ?? this.selectedDropOffTitle,
      selectedPickUpID: selectedPickUpID ?? this.selectedPickUpID, // Updated copyWith
      selectedDropOffID: selectedDropOffID ?? this.selectedDropOffID, // Updated copyWith
      currentLocationTypeBeingSet:
      currentLocationTypeBeingSet ?? this.currentLocationTypeBeingSet,
    );
  }
}

class LocationNotifier extends StateNotifier<LocationState> {
  LocationNotifier() : super(LocationState());

  void setPickUpLocation(String address, double lat, double lng,
      {String? title, String? id}) {
    state = state.copyWith(
      selectedPickUpAddress: address,
      selectedPickUpLat: lat,
      selectedPickUpLng: lng,
      selectedPickUpTitle: title,
      selectedPickUpID: id,
    );
  }

  void setDropOffLocation(String address, double lat, double lng,
      {String? title, String? id}) {
    state = state.copyWith(
      selectedDropOffAddress: address,
      selectedDropOffLat: lat,
      selectedDropOffLng: lng,
      selectedDropOffTitle: title,
      selectedDropOffID: id,
    );
  }

  void setCurrentLocationTypeBeingSet(LocationType type) {
    state = state.copyWith(currentLocationTypeBeingSet: type);
  }

  void clearLocationTypeBeingSet() {
    state = state.copyWith(currentLocationTypeBeingSet: null);
  }
}

final locationProvider = StateNotifierProvider<LocationNotifier, LocationState>(
      (ref) => LocationNotifier(),
);

class Address {
  final int id;
  final String? label;
  final String address;
  final double latitude;
  final double longitude;

  Address({
    required this.id,
    this.label,
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    double parseValue(dynamic value) {
      if (value is num) { // Check if the value is already a number
        return value.toDouble();
      }
      if (value is String) { // If it's a string, try to parse it
        return double.tryParse(value) ?? 0.0;
      }
      return 0.0; // Default to 0.0 for any other type
    }

    return Address(
      id: json['id'],
      label: json['label'],
      address: json['address'],
      latitude: parseValue(json['latitude']),
      longitude: parseValue(json['longitude']),
    );
  }
}

class AddressApiService {
  final Dio _dio;
  final Ref _ref;

  AddressApiService(this._ref)
      : _dio = Dio(
    BaseOptions(
      baseUrl: Constants.baseUrl1,
      followRedirects: true,
      maxRedirects: 5,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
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

  static const String _tokenKey = 'client_token';

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<List<Address>> fetchAddresses() async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    // Get the current locale from the provider
    final locale = _ref.read(localeProvider);
    final languageCode = locale.languageCode;

    try {
      final response = await _dio.get(
        '${Constants.baseUrl1}/client/addresses',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'Accept-Language': languageCode, // Add this line
          },
        ),
      );

      if (response.statusCode == 200) {
        final List<dynamic> addressJson = response.data['data']['addresses'];
        return addressJson.map((json) => Address.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load addresses: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }
}

final addressListProvider = FutureProvider<List<Address>>((ref) async {
  final apiService = AddressApiService(ref);
  return apiService.fetchAddresses();
});

class Package {
  final int id;
  final String title;
  final int days;

  Package({required this.id, required this.title, required this.days});

  factory Package.fromJson(Map<String, dynamic> json) {
    return Package(
      id: json['id'],
      title: json['title'],
      days: json['days'],
    );
  }
}

class PackageApiService {
  final Dio _dio;
  final Ref _ref;

  PackageApiService(this._ref)
      : _dio = Dio(
    BaseOptions(
      baseUrl: Constants.baseUrl1,
      followRedirects: true,
      maxRedirects: 5,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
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

  static const String _tokenKey = 'client_token';

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<List<Package>> fetchPackages() async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    final locale = _ref.read(localeProvider);
    final languageCode = locale.languageCode;

    try {
      final response = await _dio.get(
        '${Constants.baseUrl1}/client/subscriptions/car/packages',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'Accept-Language': languageCode,
          },
        ),
      );
      if (response.statusCode == 200) {
        final jsonResponse = response.data;

        if (jsonResponse['status'] == true &&
            jsonResponse['data'] != null &&
            jsonResponse['data']['packages'] is List) {
          final List<
              dynamic> packageListJson = jsonResponse['data']['packages'];

          return packageListJson
              .map((json) => Package.fromJson(json))
              .toList();
        } else {
          throw Exception('Invalid data structure in API response');
        }
      } else {
        throw Exception(
            'Failed to load packages. Status code: ${response.statusCode}');
      }
    } on DioException catch (e) {
      if (e.response != null) {
        print('DioError response data: ${e.response!.data}');
        print('DioError response headers: ${e.response!.headers}');
        print(
            'DioError response requestOptions: ${e.response!.requestOptions}');
      } else {
        print('DioError: ${e.message}');
      }
      throw Exception(
          'Failed to connect to the API. Check your network connection.');
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }
}

final packageListProvider = FutureProvider<List<Package>>((ref) async {
  final apiService = PackageApiService(ref);
  return apiService.fetchPackages();
});