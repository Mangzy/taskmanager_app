import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/api_response.dart';
import '../models/task.dart';
import '../config/api_config.dart';

class ApiService {
  // Singleton pattern
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String? _token;

  // Get base URL from config
  String get baseUrl => ApiConfig.baseUrl;

  // Initialize token from storage
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
  }

  // Save token to storage
  Future<void> _saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  // Remove token from storage
  Future<void> _removeToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  // Check if user is authenticated
  bool get isAuthenticated => _token != null && _token!.isNotEmpty;

  // Get headers with authentication
  Map<String, String> get _headers {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  // Handle API response
  ApiResponse<T> _handleResponse<T>(
    http.Response response,
    T Function(dynamic)? fromJson,
  ) {
    try {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        // Try to decode as JSON
        final dynamic rawData = json.decode(response.body);

        // Check if this is a direct array (for tasks endpoint)
        if (rawData is List) {
          return ApiResponse<T>(
            success: true,
            message: 'Success',
            data: fromJson != null ? fromJson(rawData) : rawData as T,
          );
        }

        // Check if this is an object
        if (rawData is Map<String, dynamic>) {
          final Map<String, dynamic> data = rawData;

          // Check if this is a Laravel-style response with 'status' field
          if (data.containsKey('status')) {
            if (data['status'] == 'success') {
              // For AuthData, we need to restructure the response
              if (T.toString().contains('AuthData')) {
                final authData = {
                  'token': data['access_token'],
                  'user': data['user'],
                };

                return ApiResponse<T>(
                  success: true,
                  message: 'Login successful',
                  data: fromJson != null ? fromJson(authData) : authData as T,
                );
              }

              // For Task updates, extract the task data
              if (T.toString().contains('Task') && data.containsKey('task')) {
                return ApiResponse<T>(
                  success: true,
                  message: data['message'] ?? 'Success',
                  data: fromJson != null
                      ? fromJson(data['task'])
                      : data['task'] as T,
                );
              }

              // Generic success response
              return ApiResponse<T>(
                success: true,
                message: data['message'] ?? 'Success',
                data: fromJson != null ? fromJson(data) : data as T,
              );
            } else {
              return ApiResponse.error(data['message'] ?? 'Request failed');
            }
          }

          // Standard format - try to parse as-is
          return ApiResponse.fromJson(data, fromJson);
        }

        // Fallback
        return ApiResponse.error('Unexpected response format');
      } else {
        final Map<String, dynamic> data = json.decode(response.body);
        return ApiResponse.error(data['message'] ?? 'Unknown error');
      }
    } catch (e) {
      return ApiResponse.error('Failed to parse response: $e');
    }
  }

  // AUTHENTICATION ENDPOINTS

  Future<ApiResponse<AuthData>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: _headers,
        body: json.encode({'name': name, 'email': email, 'password': password}),
      );

      final result = _handleResponse<AuthData>(
        response,
        (data) => AuthData.fromJson(data),
      );

      if (result.success && result.data != null) {
        await _saveToken(result.data!.token);
      }

      return result;
    } catch (e) {
      return ApiResponse.error('Network error: $e');
    }
  }

  Future<ApiResponse<AuthData>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/login'),
            headers: _headers,
            body: json.encode({'email': email, 'password': password}),
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw Exception(
                'Connection timeout - make sure your backend server is running',
              );
            },
          );

      final result = _handleResponse<AuthData>(
        response,
        (data) => AuthData.fromJson(data),
      );

      if (result.success && result.data != null) {
        await _saveToken(result.data!.token);
      }

      return result;
    } catch (e) {
      if (e.toString().contains('Connection refused') ||
          e.toString().contains('SocketException')) {
        return ApiResponse.error(
          'Cannot connect to server. Make sure your backend is running on port 8000',
        );
      }
      return ApiResponse.error('Network error: $e');
    }
  }

  Future<void> logout() async {
    await _removeToken();
  }

  // TASKS ENDPOINTS

  Future<ApiResponse<List<Task>>> getTasks() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/tasks'),
        headers: _headers,
      );

      return _handleResponse<List<Task>>(
        response,
        (data) => (data as List).map((item) => Task.fromJson(item)).toList(),
      );
    } catch (e) {
      return ApiResponse.error('Network error: $e');
    }
  }

  Future<ApiResponse<Task>> getTask(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/tasks/$id'),
        headers: _headers,
      );

      return _handleResponse<Task>(response, (data) => Task.fromJson(data));
    } catch (e) {
      return ApiResponse.error('Network error: $e');
    }
  }

  Future<ApiResponse<Task>> createTask(Task task) async {
    try {
      final requestBody = json.encode(task.toCreateJson());

      final response = await http.post(
        Uri.parse('$baseUrl/tasks'),
        headers: _headers,
        body: requestBody,
      );

      return _handleResponse<Task>(response, (data) => Task.fromJson(data));
    } catch (e) {
      return ApiResponse.error('Network error: $e');
    }
  }

  Future<ApiResponse<Task>> updateTask(int id, Task task) async {
    try {
      final requestBody = json.encode(task.toUpdateJson());

      final response = await http.put(
        Uri.parse('$baseUrl/tasks/$id'),
        headers: _headers,
        body: requestBody,
      );
      return _handleResponse<Task>(response, (data) => Task.fromJson(data));
    } catch (e) {
      return ApiResponse.error('Network error: $e');
    }
  }

  Future<ApiResponse<dynamic>> deleteTask(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/tasks/$id'),
        headers: _headers,
      );

      return _handleResponse<dynamic>(response, null);
    } catch (e) {
      return ApiResponse.error('Network error: $e');
    }
  }

  Future<ApiResponse<Task>> completeTask(int id) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/tasks/$id/complete'),
        headers: _headers,
      );

      return _handleResponse<Task>(response, (data) => Task.fromJson(data));
    } catch (e) {
      return ApiResponse.error('Network error: $e');
    }
  }

  // CATEGORIES ENDPOINTS

  Future<ApiResponse<List<Category>>> getCategories() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/categories'),
        headers: _headers,
      );

      return _handleResponse<List<Category>>(
        response,
        (data) =>
            (data as List).map((item) => Category.fromJson(item)).toList(),
      );
    } catch (e) {
      return ApiResponse.error('Network error: $e');
    }
  }

  Future<ApiResponse<Category>> createCategory({
    required String name,
    String? description,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/categories'),
        headers: _headers,
        body: json.encode({'name': name, 'description': description}),
      );

      return _handleResponse<Category>(
        response,
        (data) => Category.fromJson(data),
      );
    } catch (e) {
      return ApiResponse.error('Network error: $e');
    }
  }

  Future<ApiResponse<Category>> updateCategory(
    int id, {
    required String name,
    String? description,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/categories/$id'),
        headers: _headers,
        body: json.encode({'name': name, 'description': description}),
      );

      return _handleResponse<Category>(
        response,
        (data) => Category.fromJson(data),
      );
    } catch (e) {
      return ApiResponse.error('Network error: $e');
    }
  }

  Future<ApiResponse<dynamic>> deleteCategory(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/categories/$id'),
        headers: _headers,
      );

      return _handleResponse<dynamic>(response, null);
    } catch (e) {
      return ApiResponse.error('Network error: $e');
    }
  }
}
