import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tawsilii/app/extensions.dart';

import 'forget_password_viewmodel.dart';

class ForgetPasswordState {
  final String? phoneNumber;
  final String? otp;
  final String? newPassword;
  final String? confirmPassword;
  final bool isLoading;
  final String? error;
  final bool otpSent;
  final bool passwordReset;

  ForgetPasswordState({
    this.phoneNumber,
    this.otp,
    this.newPassword,
    this.confirmPassword,
    this.isLoading = false,
    this.error,
    this.otpSent = false,
    this.passwordReset = false,
  });

  ForgetPasswordState copyWith({
    String? phoneNumber,
    String? otp,
    String? newPassword,
    String? confirmPassword,
    bool? isLoading,
    String? error,
    bool? otpSent,
    bool? passwordReset,
  }) {
    return ForgetPasswordState(
      phoneNumber: phoneNumber ?? this.phoneNumber,
      otp: otp ?? this.otp,
      newPassword: newPassword ?? this.newPassword,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      otpSent: otpSent ?? this.otpSent,
      passwordReset: passwordReset ?? this.passwordReset,
    );
  }
}

class ForgetPasswordNotifier extends StateNotifier<ForgetPasswordState> {
  final Ref ref;

  ForgetPasswordNotifier(this.ref) : super(ForgetPasswordState());

  void updatePhoneNumber(String phoneNumber) {
    state = state.copyWith(phoneNumber: phoneNumber);
  }

  void updateOtp(String otp) {
    state = state.copyWith(otp: otp);
  }

  void updateNewPassword(String newPassword) {
    state = state.copyWith(newPassword: newPassword);
  }

  void updateConfirmPassword(String confirmPassword) {
    state = state.copyWith(confirmPassword: confirmPassword);
  }

  Future<void> sendOtp() async {
    if (state.phoneNumber == null || state.phoneNumber!.isEmpty) {
      state = state.copyWith(error: 'Please enter your phone number');
      return;
    }

    if (!state.phoneNumber!.isValidPhoneNumber()) {
      state = state.copyWith(error: 'Please enter a valid phone number');
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      await ref
          .read(authApiServiceProvider)
          .requestPasswordResetOtp(state.phoneNumber!);
      state = state.copyWith(
        isLoading: false,
        otpSent: true,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> resetPassword() async {
    if (state.otp == null || state.otp!.isEmpty) {
      state = state.copyWith(error: 'Please enter the OTP');
      return;
    }

    if (state.newPassword == null || state.newPassword!.isEmpty) {
      state = state.copyWith(error: 'Please enter a new password');
      return;
    }

    if (state.newPassword != state.confirmPassword) {
      state = state.copyWith(error: 'Passwords do not match');
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      await ref.read(authApiServiceProvider).verifyOtpAndResetPassword(
        phoneNumber: state.phoneNumber!,
        otp: state.otp!,
        newPassword: state.newPassword!,
      );
      state = state.copyWith(
        isLoading: false,
        passwordReset: true,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final forgetPasswordProvider =
StateNotifierProvider<ForgetPasswordNotifier, ForgetPasswordState>((ref) {
  return ForgetPasswordNotifier(ref);
});