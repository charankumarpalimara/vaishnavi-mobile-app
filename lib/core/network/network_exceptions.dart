/// Typed Exception hierarchy for network and API operations
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic details;

  const ApiException({
    required this.message,
    this.statusCode,
    this.details,
  });

  factory ApiException.fromStatusCode(int code, [String? customMessage]) {
    switch (code) {
      case 400:
        return BadRequestException(customMessage ?? 'Bad request. Please verify your input.');
      case 401:
        return UnauthorizedException(customMessage ?? 'Session expired or unauthenticated. Please sign in.');
      case 403:
        return ForbiddenException(customMessage ?? 'You do not have permission to perform this action.');
      case 404:
        return NotFoundException(customMessage ?? 'Requested resource was not found.');
      case 408:
      case 504:
        return TimeoutNetworkException(customMessage ?? 'Connection timed out. Please check your internet connection.');
      case 500:
      case 502:
      case 503:
        return ServerException(customMessage ?? 'Server temporarily unavailable. Please try again shortly.');
      default:
        return ApiException(
          message: customMessage ?? 'Something went wrong (code $code).',
          statusCode: code,
        );
    }
  }

  @override
  String toString() => message;
}

class BadRequestException extends ApiException {
  const BadRequestException(String message)
      : super(message: message, statusCode: 400);
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException(String message)
      : super(message: message, statusCode: 401);
}

class ForbiddenException extends ApiException {
  const ForbiddenException(String message)
      : super(message: message, statusCode: 403);
}

class NotFoundException extends ApiException {
  const NotFoundException(String message)
      : super(message: message, statusCode: 404);
}

class ServerException extends ApiException {
  const ServerException(String message)
      : super(message: message, statusCode: 500);
}

class TimeoutNetworkException extends ApiException {
  const TimeoutNetworkException(String message)
      : super(message: message, statusCode: 408);
}

class NoInternetException extends ApiException {
  const NoInternetException([String message = 'No internet connection detected. Please check your network.'])
      : super(message: message);
}
