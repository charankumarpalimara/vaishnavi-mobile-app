/// Standard API response wrapper matching backend payload schema
class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? message;
  final int? statusCode;
  final int? count;
  final Map<String, dynamic>? meta;

  const ApiResponse({
    required this.success,
    this.data,
    this.message,
    this.statusCode,
    this.count,
    this.meta,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json, {
    int? statusCode,
    T Function(dynamic rawData)? fromJson,
  }) {
    final success = json['success'] == true;
    final message = json['message']?.toString();
    final count = (json['count'] as num?)?.toInt();
    final meta = json['meta'] as Map<String, dynamic>?;

    T? parsedData;
    if (json.containsKey('data')) {
      final raw = json['data'];
      if (raw != null) {
        if (fromJson != null) {
          parsedData = fromJson(raw);
        } else if (raw is T) {
          parsedData = raw;
        }
      }
    }

    return ApiResponse<T>(
      success: success,
      data: parsedData,
      message: message,
      statusCode: statusCode,
      count: count,
      meta: meta,
    );
  }

  factory ApiResponse.failure({
    required String message,
    int? statusCode,
  }) {
    return ApiResponse<T>(
      success: false,
      message: message,
      statusCode: statusCode,
    );
  }
}
