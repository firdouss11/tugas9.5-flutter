class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;
  final Map<String, dynamic>? errors;

  ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? dataConverter,
  ) {
    return ApiResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: json['data'] != null && dataConverter != null
          ? dataConverter(json['data'])
          : null,
      errors: json['errors'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson(Map<String, dynamic> Function(T)? dataConverter) {
    return {
      'success': success,
      'message': message,
      'data': data != null && dataConverter != null
          ? dataConverter(data as T)
          : null,
      'errors': errors,
    };
  }

  @override
  String toString() => 'ApiResponse(success: $success, message: $message)';
}
