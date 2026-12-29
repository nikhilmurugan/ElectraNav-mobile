import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class NetworkException implements Exception {
  final String message;
  final int? statusCode;

  NetworkException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

class NetworkLayer {
  static const Duration timeoutDuration = Duration(seconds: 20);

  Future<dynamic> getRequest(String url) async {
    print("GET ---> $url");

    final response = await http
        .get(
          Uri.parse(url),
          headers: {
            'Content-Type': 'application/json',
          },
        )
        .timeout(timeoutDuration);

    print("========== HTTP STATUS ==========");
    print(response.statusCode);

    print("========== HTTP BODY ==========");
    print(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    }

    throw NetworkException(
      "GET failed (${response.statusCode})",
      response.statusCode,
    );
  }

  Future<dynamic> postRequest(
      String url, Map<String, dynamic> body) async {
    print("POST ---> $url");
    print(body);

    final response = await http
        .post(
          Uri.parse(url),
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode(body),
        )
        .timeout(timeoutDuration);

    print("========== HTTP STATUS ==========");
    print(response.statusCode);

    print("========== HTTP BODY ==========");
    print(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    }

    throw NetworkException(
      "POST failed (${response.statusCode})",
      response.statusCode,
    );
  }
}