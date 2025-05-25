
/*
import '../network/requests.dart';
import '../responses/responses.dart';

abstract class RemoteDataSource {
  Future<UserResponse> login(LoginRequest loginRequest);

  Future<UserResponse> register(RegisterRequest registerRequest);

  Future<ForgotPasswordResponse> forgotPassword(String email);

  Future<HomeResponse> getHomeData();

}

class RemoteDataSourceImpl implements RemoteDataSource {
  //final AppServiceClient _appServiceClient;

  //RemoteDataSourceImpl(this._appServiceClient);

  @override
  Future<UserResponse> login(LoginRequest loginRequest) async {
    return await _appServiceClient.login(
        loginRequest.phoneNumber, loginRequest.password);
  }

  @override
  Future<ForgotPasswordResponse> forgotPassword(String email) async {
    return await _appServiceClient.forgotPassword(email);
  }

  @override
  Future<UserResponse> register(
      RegisterRequest registerRequest) async {
    return await _appServiceClient.register(
        registerRequest.userName,
        registerRequest.countryMobileCode,
        registerRequest.mobileNumber,
        registerRequest.email,
        registerRequest.password,
        "");
  }

  @override
  Future<HomeResponse> getHomeData() {
    // TODO: implement getHomeData
    throw UnimplementedError();
  }



}


 */