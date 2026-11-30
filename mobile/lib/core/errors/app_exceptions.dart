class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic details;

  AppException(this.message, {this.code, this.details});

  @override
  String toString() => message;
}

class LocationException extends AppException {
  LocationException(super.message, {super.code, super.details});
}

class OverpassApiException extends AppException {
  OverpassApiException(super.message, {super.code, super.details});
}

class QueueOperationException extends AppException {
  QueueOperationException(super.message, {super.code, super.details});
}

class AuthException extends AppException {
  AuthException(super.message, {super.code, super.details});
}
