import 'package:movie_app/core/result/errors.dart';

sealed class ApiResult<T extends Object?> {
  const ApiResult();
}

class Success<T extends Object?> extends ApiResult<T> {
  final T? data;

  const Success(this.data);
}

class Failure<T extends Object?> extends ApiResult<T> {
  final Errors exception;
  final String? message;

  const Failure({required this.exception, this.message});
}
