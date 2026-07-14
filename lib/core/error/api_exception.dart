enum ApiExceptionType { offline, timeout, server, invalidResponse, unknown }

class ApiException implements Exception {
  const ApiException(this.type, this.message, {this.statusCode});

  final ApiExceptionType type;
  final String message;
  final int? statusCode;

  bool get isOffline => type == ApiExceptionType.offline;

  @override
  String toString() => 'ApiException($type, $message, $statusCode)';
}
