import 'package:dartz/dartz.dart';

typedef Result<T> = Either<String, T>;

extension ResultExtension<T> on Result<T> {
  T? get valueOrNull => fold((l) => null, (r) => r);
  String? get errorOrNull => fold((l) => l, (r) => null);
  bool get isSuccess => isRight();
  bool get isFailure => isLeft();
}

Result<T> success<T>(T value) => Right(value);
Result<T> failure<T>(String error) => Left(error);

