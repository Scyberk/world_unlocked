// lib/core/utils/result.dart
import 'package:world_unlocked/core/error/failures.dart' as core;

sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is ResultFailure<T>;

  T get valueOrThrow => switch (this) {
        Success(:final value) => value,
        ResultFailure(:final failure) =>
          throw StateError('Result is a failure: ${failure.message}'),
      };

  R fold<R>({
    required R Function(T value) onSuccess,
    required R Function(core.Failure failure) onFailure,
  }) =>
      switch (this) {
        Success(:final value) => onSuccess(value),
        ResultFailure(:final failure) => onFailure(failure),
      };
}

final class Success<T> extends Result<T> {
  const Success(this.value);
  final T value;
}

final class ResultFailure<T> extends Result<T> {
  const ResultFailure(this.failure);
  final core.Failure failure;
}

// ignore: library_prefixes
