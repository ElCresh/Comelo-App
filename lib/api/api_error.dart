import 'dart:io';

import 'package:dio/dio.dart';

/// A failed API call, as the rest of the app sees it.
sealed class ApiFailure implements Exception {
  const ApiFailure();
}

/// The server could not be reached (no connection, timeout, TLS failure).
final class NetworkFailure extends ApiFailure {
  const NetworkFailure();

  @override
  String toString() => 'NetworkFailure()';
}

/// 401: the token is missing, expired or revoked.
final class UnauthenticatedFailure extends ApiFailure {
  const UnauthenticatedFailure();

  @override
  String toString() => 'UnauthenticatedFailure()';
}

/// 404: the resource does not exist or the person is not a member.
final class NotFoundFailure extends ApiFailure {
  const NotFoundFailure();

  @override
  String toString() => 'NotFoundFailure()';
}

/// 429: too many requests; [retryAfter] comes from `Retry-After`.
final class RateLimitedFailure extends ApiFailure {
  const RateLimitedFailure(this.retryAfter);

  final Duration? retryAfter;

  @override
  String toString() => 'RateLimitedFailure($retryAfter)';
}

/// Any other status; [code] is the `error` field of the body, if any.
final class ServerFailure extends ApiFailure {
  const ServerFailure(this.status, this.code);

  final int status;
  final String? code;

  @override
  String toString() => 'ServerFailure($status, $code)';
}

/// 422: [code] is the `error` field, if any; [fields] the messages per field.
final class ValidationFailure extends ApiFailure {
  const ValidationFailure(this.code, this.fields);

  final String? code;
  final Map<String, List<String>> fields;

  @override
  String toString() => 'ValidationFailure($code, $fields)';
}

/// Maps a Dio error to an [ApiFailure].
ApiFailure apiFailureFrom(DioException e) {
  final response = e.response;
  if (response == null) {
    return const NetworkFailure();
  }
  final status = response.statusCode ?? 0;
  final body = response.data is Map ? response.data as Map : const {};
  final code = body['error'] is String ? body['error'] as String : null;
  return switch (status) {
    401 => const UnauthenticatedFailure(),
    404 => const NotFoundFailure(),
    422 => ValidationFailure(code, _fieldErrors(body['errors'])),
    429 => RateLimitedFailure(
      _retryAfter(response.headers.value('retry-after')),
    ),
    _ => ServerFailure(status, code),
  };
}

Map<String, List<String>> _fieldErrors(Object? errors) {
  if (errors is! Map) return const {};
  return {
    for (final entry in errors.entries)
      if (entry.value is List)
        '${entry.key}': [for (final message in entry.value as List) '$message'],
  };
}

/// `Retry-After` is either a number of seconds or an HTTP date.
Duration? _retryAfter(String? value) {
  if (value == null) return null;
  final seconds = int.tryParse(value.trim());
  if (seconds != null) return Duration(seconds: seconds);
  try {
    final wait = HttpDate.parse(value).difference(DateTime.now());
    return wait.isNegative ? Duration.zero : wait;
  } on FormatException {
    return null;
  } on HttpException {
    return null;
  }
}
