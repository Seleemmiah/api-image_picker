import 'dart:async';
import 'dart:convert'; // used for JASON serialization and deserialization
import 'package:flutter_secure_storage/flutter_secure_storage.dart'; // store sensitive data securely
import 'package:http/http.dart' as http;

class ApiClient {
  final String baseUrl;
  final http.Client httpClient;
  final FlutterSecureStorage storage;

  ApiClient({
    required this.baseUrl,
    http.Client? httpClient,
    FlutterSecureStorage? secureStorage,
  }) : httpClient = httpClient ?? http.Client(),
       storage = secureStorage ?? const FlutterSecureStorage();

  Future<Map<String, String>> _defaultHeaders() async {
    final token = await storage.read(key: 'access_token');  // read token from secure storage
    final headers = <String, String>{  // create a map for headers
      'Content-Type': 'application/json',  // expect a json requests
      'Accept': 'application/json', // expect a json responses
    };
    if (token != null) { // if token exists, add authorization header
      headers['Authorization'] = 'Bearer $token';  // Bearer token format
    }
    return headers;    // return headers with/without auth
  }

  Future<http.Response> get(String path, {Map<String, String>? headers}) async{
    final h = {...await _defaultHeaders(), if (headers != null) ...headers}; // merge default headers with provided headers
    final uri = Uri.parse('$baseUrl$path'); // create a URI from base URL and path
    return httpClient.get(uri, headers: h).timeout(const Duration(seconds: 15)); // make GET request with timeout

  }

  Future<http.Response> post(String path, {Map<String, String>? headers, Object? body}) async{
    final h = {...await _defaultHeaders(), if (headers != null) ...headers}; // merge default headers with provided headers
    final uri = Uri.parse('$baseUrl$path'); // create a URI from base URL and path
    return httpClient.post(uri, headers: h, body: body).timeout(const Duration(seconds: 15)); // make GET request with timeout

  }

  Future<http.Response> put(String path, {Map<String, String>? headers, Object? body}) async{
    final h = {...await _defaultHeaders(), if (headers != null) ...headers}; // merge default headers with provided headers
    final uri = Uri.parse('$baseUrl$path'); // create a URI from base URL and path
    return httpClient.put(uri, headers: h, body: body).timeout(const Duration(seconds: 15)); // make GET request with timeout

  }

  Future<http.Response> delete(String path, {Map<String, String>? headers}) async{
    final h = {...await _defaultHeaders(), if (headers != null) ...headers}; // merge default headers with provided headers
    final uri = Uri.parse('$baseUrl$path'); // create a URI from base URL and path
    return httpClient.get(uri, headers: h).timeout(const Duration(seconds: 15)); // make GET request with timeout

  }

  void dispose() => httpClient.close(); // close the http client to free resource
}