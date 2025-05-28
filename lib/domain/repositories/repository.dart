import 'package:dartz/dartz.dart';

import '../../data/network/failure.dart';
import '../../data/network/requests.dart';
import '../models/Register_request_model/register_request.dart';
import '../models/user.dart';

abstract class Repository {
  Future<Either<Failure, User>> login(LoginRequest loginRequest);

  Future<Either<Failure, String>> forgotPassword(String email);

  Future<Either<Failure, User>> register(
      RegisterRequest registerRequest);

}