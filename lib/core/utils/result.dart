import 'package:drive_me_application_v02/core/errors/failures.dart';

/// Patrón Result para encapsular éxito o error de forma explícita y segura.
class Result<T> {
  final T? data;
  final Failure? failure;

  const Result._({this.data, this.failure});

  factory Result.success(T data) => Result._(data: data);
  factory Result.failure(Failure failure) => Result._(failure: failure);

  bool get isSuccess => failure == null;
  bool get isFailure => failure != null;

  R fold<R>(
    R Function(Failure failure) onFailure,
    R Function(T data) onSuccess,
  ) {
    if (isFailure) {
      return onFailure(failure!);
    }
    return onSuccess(data as T);
  }

  void when({
    required void Function(T data) onSuccess,
    required void Function(Failure failure) onFailure,
  }) {
    if (isFailure) {
      onFailure(failure!);
    } else {
      onSuccess(data as T);
    }
  }
}
