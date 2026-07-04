import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';

abstract class AuthRepository {
  Future<Either<Failure, void>> login({
    required String login,
    required String password,
  });

  Future<Either<Failure, void>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  });

  Future<Either<Failure, void>> logout();

  Future<Either<Failure, void>> sendOtp({
    required String identifier,
    required String purpose,
  });

  Future<Either<Failure, void>> verifyOtp({
    required String identifier,
    required String otp,
  });

  Future<Either<Failure, void>> forgotPassword({
    required String identifier,
  });

  Future<Either<Failure, void>> resetPassword({
    required String identifier,
    required String otp,
    required String password,
    required String passwordConfirmation,
  });
}
