import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../constants.dart';
import 'auth_store.dart';

class ApiService {
  static const Duration _timeout = Duration(seconds: 12);

  static Future<Map<String, dynamic>> getHome() async {
    return _getJson('/home');
  }

  static Future<Map<String, dynamic>> getServices() async {
    return _getJson('/services');
  }

  static Future<Map<String, dynamic>> getSindbad() async {
    return _getJson('/sindbad/feed');
  }

  static Future<Map<String, dynamic>> getMapPoints() async {
    return _getJson('/map/points');
  }

  static Future<Map<String, dynamic>> getFisherReports() async {
    return _getJson('/reports/fisher');
  }

  static Future<Map<String, dynamic>> getSeaReports() async {
    return _getJson('/reports/sea');
  }

  static Future<Map<String, dynamic>> getBookings() async {
    return _getJson('/bookings');
  }

  static Future<Map<String, dynamic>> getProfile() async {
    return _getJson('/auth/me');
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final data = await _postJson(
      '/auth/login',
      body: {'email': email, 'password': password},
    );
    await AuthStore.setToken(data['token'] as String);
    return data;
  }

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final data = await _postJson(
      '/auth/register',
      body: {'name': name, 'email': email, 'password': password},
    );
    await AuthStore.setToken(data['token'] as String);
    return data;
  }

  static Future<void> logout() async {
    await AuthStore.setToken(null);
  }

  static Future<Map<String, dynamic>> createBooking({
    required String title,
    required String date,
  }) async {
    return _postJson(
      '/bookings',
      body: {'title': title, 'date': date},
      expectedStatus: 201,
    );
  }

  static Future<Map<String, dynamic>> createSindbadReport({
    required String title,
    required String description,
    required String tag,
    required String imageUrl,
  }) async {
    return _postJson(
      '/sindbad/report',
      body: {
        'title': title,
        'description': description,
        'tag': tag,
        'imageUrl': imageUrl,
      },
      expectedStatus: 201,
    );
  }

  static Future<Map<String, dynamic>> createSeaReport({
    required String type,
    required String location,
    required String severity,
    required String imageUrl,
  }) async {
    return _postJson(
      '/reports/sea',
      body: {
        'type': type,
        'location': location,
        'severity': severity,
        'imageUrl': imageUrl,
      },
      expectedStatus: 201,
    );
  }

  static Future<Map<String, dynamic>> uploadImage(File file) async {
    final uri = Uri.parse('$apiBaseUrl/uploads');
    final request = http.MultipartRequest('POST', uri);

    // add headers except content-type
    final headers = _headers();
    headers.remove('Content-Type');
    request.headers.addAll(headers);

    final multipart = http.MultipartFile.fromBytes(
      'file',
      await file.readAsBytes(),
      filename: file.path.split(Platform.pathSeparator).last,
    );
    request.files.add(multipart);

    final streamed = await request.send().timeout(_timeout);
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Upload failed: ${response.statusCode}');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> _getJson(String path) async {
    final uri = Uri.parse('$apiBaseUrl$path');
    final response = await http.get(uri, headers: _headers()).timeout(_timeout);

    if (response.statusCode != 200) {
      throw Exception('Request failed: ${response.statusCode}');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> _postJson(
    String path, {
    required Map<String, dynamic> body,
    int expectedStatus = 200,
  }) async {
    final uri = Uri.parse('$apiBaseUrl$path');
    final response = await http
        .post(uri, headers: _headers(), body: jsonEncode(body))
        .timeout(_timeout);

    if (response.statusCode != expectedStatus) {
      throw Exception('Request failed: ${response.statusCode}');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Map<String, String> _headers() {
    final headers = <String, String>{'Content-Type': 'application/json'};
    final token = AuthStore.token;
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }
}
