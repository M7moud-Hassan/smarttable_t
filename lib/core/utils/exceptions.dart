import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:smart_table_app/core/extensions/context_extensions.dart';

class ServerException implements Exception {
  final String? message;
  ServerException(this.message);
}

class AuthenticationException extends ServerException {
  AuthenticationException(super.message);
}

bool isAuthenticationFailure({
  required int? statusCode,
  Object? response,
}) {
  if (statusCode == HttpStatus.unauthorized) return true;
  if (statusCode != HttpStatus.forbidden) return false;

  return _containsInvalidTokenMessage(response);
}

bool _containsInvalidTokenMessage(Object? value) {
  if (value is Map) {
    return value.values.any(_containsInvalidTokenMessage);
  }
  if (value is Iterable) {
    return value.any(_containsInvalidTokenMessage);
  }
  if (value is! String) return false;

  final normalized = value
      .toLowerCase()
      .replaceAll(RegExp(r'[_-]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return normalized.contains('invalid token') ||
      normalized.contains('token is invalid') ||
      normalized.contains('expired token') ||
      normalized.contains('token expired') ||
      normalized.contains('token has expired');
}

enum RequestErrorKind {
  offline('offline'),
  unreachable('unreachable'),
  serverUnavailable('server'),
  timeout('timeout'),
  rejected('rejected'),
  sessionExpired('session_expired');

  const RequestErrorKind(this.assetName);

  final String assetName;

  String get asset => 'assets/png/error_$assetName.png';
}

class RequestException implements Exception {
  const RequestException(this.kind);

  final RequestErrorKind kind;
}

RequestErrorKind requestErrorKind(Object? error) => switch (error) {
      RequestException(:final kind) => kind,
      AuthenticationException() => RequestErrorKind.sessionExpired,
      TimeoutException() => RequestErrorKind.timeout,
      SocketException() || HandshakeException() => RequestErrorKind.unreachable,
      _ => RequestErrorKind.rejected,
    };

String? exceptionHandler({
  required BuildContext context,
  Object? exception,
}) {
  final locale = context.locale;
  return switch (requestErrorKind(exception)) {
    RequestErrorKind.offline => locale.noInternet,
    RequestErrorKind.unreachable => locale.serviceUnreachable,
    RequestErrorKind.serverUnavailable => locale.serviceUnavailable,
    RequestErrorKind.timeout => locale.requestTimedOut,
    RequestErrorKind.sessionExpired => locale.sessionExpired,
    RequestErrorKind.rejected =>
      exception is ServerException ? exception.message : null,
  };
}
