import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../domain/usecase/login_usecase.dart';
import '../../../base/State_renderer/state_renderer.dart';
import '../../../base/State_renderer/state_renderer_impl.dart';

class LoginState {
  final String phoneNumber;
  final String password;
  final bool isPhoneNumberValid;
  final bool isPasswordValid;
  final FlowState? flowState;
  final bool isLoggedIn;

  const LoginState({
    this.phoneNumber = '',
    this.password = '',
    this.isPhoneNumberValid = true,
    this.isPasswordValid = true,
    this.flowState,
    this.isLoggedIn = false,
  });

  bool get areAllInputsValid => isPhoneNumberValid && isPasswordValid;

  LoginState copyWith({
    String? phoneNumber,
    String? password,
    bool? isPhoneNumberValid,
    bool? isPasswordValid,
    FlowState? flowState,
    bool? isLoggedIn,
  }) {
    return LoginState(
      phoneNumber: phoneNumber ?? this.phoneNumber,
      password: password ?? this.password,
      isPhoneNumberValid: isPhoneNumberValid ?? this.isPhoneNumberValid,
      isPasswordValid: isPasswordValid ?? this.isPasswordValid,
      flowState: flowState,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
    );
  }
}

class LoginViewModel extends StateNotifier<LoginState> {
  final LoginUseCase _loginUseCase;

  LoginViewModel(this._loginUseCase) : super(const LoginState());

  void setPhoneNumber(String phoneNumber) {
    state = state.copyWith(
      phoneNumber: phoneNumber,
      isPhoneNumberValid: phoneNumber.isNotEmpty,
    );
  }

  void setPassword(String password) {
    state = state.copyWith(
      password: password,
      isPasswordValid: password.isNotEmpty,
    );
  }

  bool get areAllInputsValid => state.areAllInputsValid;

  Future<void> login() async {
    // Show loading
    state = state.copyWith(
      flowState: LoadingState(stateRendererType: StateRendererType.popupLoadingState),
    );

    final result = await _loginUseCase.execute(
      LoginUseCaseInput(state.phoneNumber, state.password),
    );

    result.fold(
          (failure) {
        state = state.copyWith(
          flowState: ErrorState(StateRendererType.popupErrorState, failure.message),
        );
      },
          (_) {
        state = state.copyWith(
          isLoggedIn: true,
          flowState: null, // Remove popup
        );
      },
    );
  }
}
