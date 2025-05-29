import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/constants.dart';




class SignUpState {
  final bool isLoading;
  final String? error;
  final bool isSignedUp;

  SignUpState({this.isLoading = false, this.error, this.isSignedUp = false});

  SignUpState copyWith({bool? isLoading, String? error, bool? isSignedUp}) {
    return SignUpState(
      isLoading: isLoading ?? this.isLoading,
      error: error, // error is not nullable, so pass null to clear
      isSignedUp: isSignedUp ?? this.isSignedUp,
    );
  }
}












final dioProvider = Provider<Dio>((ref) {
  return Dio(BaseOptions(
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  ));
});

class AuthServiceRegistration {
  final Dio _dio;

  AuthServiceRegistration(this._dio);


  Future<Map<String, dynamic>> registerUser({
    required String firstName,
    required String lastName,
    required String phone,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
          '${Constants.baseUrl}/v1/auth/client/register',

    data: {
          'first_name': firstName,
          'last_name': lastName,
          'phone': phone,
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        if (response.data['status'] == true) {
          return {
            'success': true,
            'data': response.data['data'],
            'message': response.data['message'],
          };
        } else {
          return {
            'success': false,
            'message': response.data['message'] ?? 'Registration failed',
          };
        }
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Server error: ${response.statusCode}',
        };
      }
    } on DioException catch (e) {
      String errorMessage = 'Network error occurred';
      if (e.response != null) {
        errorMessage = e.response!.data['message'] ?? 'Error: ${e.response!.statusCode}';
      } else {
        errorMessage = e.message ?? 'Unknown network error';
      }
      return {
        'success': false,
        'message': errorMessage,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'An unexpected error occurred: ${e.toString()}',
      };
    }
  }


}

final AuthServiceProvider = Provider((ref) => AuthServiceRegistration(ref.read(dioProvider)));






class SignUpNotifier extends StateNotifier<SignUpState> {
  final AuthServiceRegistration _signUpAuthService;

  SignUpNotifier(this._signUpAuthService) : super(SignUpState());

  Future<void> signUp({
    required String firstName,
    required String lastName,
    required String phone,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, error: null); // Reset error
    try {
      final result = await _signUpAuthService.registerUser(
        firstName: firstName,
        lastName: lastName,
        phone: phone,
        email: email,
        password: password,
      );

      if (result['success']) {
        state = state.copyWith(isLoading: false, isSignedUp: true);
        // Optionally, you might want to store the token from result['data']['user']['token']
        // using shared_preferences or flutter_secure_storage for subsequent authenticated requests.
        print('Registration successful: ${result['message']}');
        print('User Token: ${result['data']['user']['token']}');
      } else {
        state = state.copyWith(isLoading: false, error: result['message'], isSignedUp: false);
        print('Registration failed: ${result['message']}');
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString(), isSignedUp: false);
      print('An error occurred during signup: $e');
    }
  }
}

final signUpProvider = StateNotifierProvider<SignUpNotifier, SignUpState>(
      (ref) => SignUpNotifier(ref.read(AuthServiceProvider)),
);









