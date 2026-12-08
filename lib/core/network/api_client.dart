import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<Map<String, String>> _headers({
    bool json = true,
    bool authenticated = true,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('indo_estate_access_token');

    return {
      if (json) 'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (authenticated && token != null && token.isNotEmpty)
        'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, dynamic>> postJson(
      String path,
      Map<String, dynamic> body, {
        bool authenticated = true,
        Duration? timeout,
      }) {
    return _send(() async {
      return _client
          .post(
        _uri(path),
        headers: await _headers(authenticated: authenticated),
        body: jsonEncode(body),
      )
          .timeout(timeout ?? ApiConfig.requestTimeout);
    });
  }
  Future<Map<String, dynamic>> putJson(
    String path,
    Map<String, dynamic> body,
  ) {
    return _send(() async {
      return _client
          .put(
            _uri(path),
            headers: await _headers(),
            body: jsonEncode(body),
          )
          .timeout(ApiConfig.requestTimeout);
    });
  }

  Future<Map<String, dynamic>> patchJson(
    String path,
    Map<String, dynamic> body,
  ) {
    return _send(() async {
      return _client
          .patch(
            _uri(path),
            headers: await _headers(),
            body: jsonEncode(body),
          )
          .timeout(ApiConfig.requestTimeout);
    });
  }

  Future<Map<String, dynamic>> getJson(String path) {
    return _send(() async {
      return _client
          .get(_uri(path), headers: await _headers())
          .timeout(ApiConfig.requestTimeout);
    });
  }

  Future<List<Map<String, dynamic>>> getListJson(String path) async {
    try {
      final response = await _client
          .get(_uri(path), headers: await _headers())
          .timeout(ApiConfig.requestTimeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));

        if (decoded is List) {
          return decoded
              .whereType<Map>()
              .map((item) => Map<String, dynamic>.from(item))
              .toList();
        }

        throw ApiException('The server returned an unexpected response.');
      }

      _handle(response);
      return const [];
    } on TimeoutException {
      throw ApiException(
        'The server is taking too long to respond. Please try again.',
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        'Cannot reach the server. Check your internet connection and backend address.',
      );
    }
  }

  Future<Map<String, dynamic>> uploadFile(
    String path, {
    required Uint8List bytes,
    required String fileName,
  }) async {
    try {
      final request = http.MultipartRequest('POST', _uri(path));
      request.headers.addAll(await _headers(json: false));

      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: fileName,
        ),
      );

      final streamed =
          await _client.send(request).timeout(ApiConfig.requestTimeout);

      final response = await http.Response.fromStream(streamed)
          .timeout(ApiConfig.requestTimeout);

      return _handle(response);
    } on TimeoutException {
      throw ApiException(
        'The file upload is taking too long. Please try again.',
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        'The file could not be uploaded. Check your connection and try again.',
      );
    }
  }

  Future<void> delete(String path) async {
    await _send(() async {
      return _client
          .delete(_uri(path), headers: await _headers())
          .timeout(ApiConfig.requestTimeout);
    });
  }

  Uri _uri(String path) => Uri.parse('${ApiConfig.baseUrl}$path');

  Future<Map<String, dynamic>> _send(
    Future<http.Response> Function() request,
  ) async {
    try {
      return _handle(await request());
    } on TimeoutException {
      throw ApiException(
        'The server is taking too long to respond. Please try again.',
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        'Cannot reach the server. Check your internet connection and backend address.',
      );
    }
  }

  Map<String, dynamic> _handle(http.Response response) {
    Map<String, dynamic> data = {};

    if (response.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));

        if (decoded is Map) {
          data = Map<String, dynamic>.from(decoded);
        }
      } catch (_) {}
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }

    final errors = data['errors'];

    if (errors is Map && errors.isNotEmpty) {
      throw ApiException(
        errors.values.map((value) => value.toString()).join('\n'),
        statusCode: response.statusCode,
      );
    }

    final message = data['message'] ?? data['detail'];

    if (message is String && message.isNotEmpty) {
      throw ApiException(message, statusCode: response.statusCode);
    }

    if (response.statusCode == 401 || response.statusCode == 403) {
      throw ApiException(
        'Invalid login details or access denied. Please check your account.',
        statusCode: response.statusCode,
      );
    }

    throw ApiException(
      'Something went wrong (error ${response.statusCode}). Please try again.',
      statusCode: response.statusCode,
    );
  }
}
