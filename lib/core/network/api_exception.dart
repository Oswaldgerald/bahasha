class ApiException implements Exception {
  const ApiException({
    required this.code,
    required this.message,
    this.statusCode,
    this.fields = const {},
  });

  final String code;
  final String message;
  final int? statusCode;
  final Map<String, List<String>> fields;

  static const _unauthorized = 401;
  static const _forbidden = 403;

  bool get isUnauthorized => statusCode == _unauthorized;

  /// Whether the server refused the sign-in itself, unlike a network failure.
  bool get endsSession => isUnauthorized || statusCode == _forbidden;

  @override
  String toString() => message;
}
