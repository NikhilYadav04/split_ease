class ApiException implements Exception {
  final int? statusCode;
  final String message;
  final bool isNetworkError;

  const ApiException({
    this.statusCode,
    required this.message,
    this.isNetworkError = false,
  });

  /// True when the server returned a 4xx client error
  bool get isClientError => statusCode != null && statusCode! >= 400 && statusCode! < 500;

  /// True when the server returned a 5xx server error
  bool get isServerError => statusCode != null && statusCode! >= 500;

  @override
  String toString() => 'ApiException(${statusCode ?? 'network'}): $message';
}
