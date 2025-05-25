
import 'package:dartz/dartz.dart';

import '../../data/network/failure.dart';
import '../../data/network/requests.dart';
import '../models/user.dart';
import '../repositories/repository.dart';
import 'base_usecase.dart';

class LoginUseCase implements BaseUseCase<LoginUseCaseInput, User> {
  final Repository _repository;

  LoginUseCase(this._repository);

  @override
  Future<Either<Failure, User>> execute(
      LoginUseCaseInput input) async {
    return await _repository.login(LoginRequest(input.phoneNumber, input.password));
  }
}

class LoginUseCaseInput {
  String phoneNumber;
  String password;

  LoginUseCaseInput(this.phoneNumber, this.password);
}