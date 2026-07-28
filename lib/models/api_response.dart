// api_response.dart
class ApiResponse<T> {
  final bool success;
  final String? message;
  final dynamic data;
  final List<String>? errors;

  ApiResponse({required this.success, this.message, this.data, this.errors});

  factory ApiResponse.fromJson(Map<String, dynamic> json) {
    return ApiResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String?,
      data: json['data'],
      errors: (json['errors'] as List?)?.map((e) => e.toString()).toList(),
    );
  }
}
