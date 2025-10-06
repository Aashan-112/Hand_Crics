import 'dart:convert';
import 'package:http/http.dart' as http;

// Configure base URL via --dart-define=API_BASE_URL=...
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:3001', // Android emulator loopback to host
);

class ApiService {
  final http.Client _client;
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Uri _uri(String path) => Uri.parse('$apiBaseUrl$path');

  Future<Map<String, dynamic>> health() async {
    final res = await _client.get(_uri('/api/health'));
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    throw Exception('Health check failed: ${res.statusCode} ${res.body}');
  }

  Future<List<dynamic>> leaderboard() async {
    final res = await _client.get(_uri('/api/leaderboard'));
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return jsonDecode(res.body) as List<dynamic>;
    }
    throw Exception('Leaderboard failed: ${res.statusCode} ${res.body}');
  }

  Future<Map<String, dynamic>> createUser({
    required String username,
    required String email,
    String? avatarUrl,
  }) async {
    final res = await _client.post(
      _uri('/api/users'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'email': email,
        if (avatarUrl != null) 'avatarUrl': avatarUrl,
      }),
    );
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    throw Exception('Create user failed: ${res.statusCode} ${res.body}');
  }

  Future<Map<String, dynamic>> recordGame({
    required String userId,
    required int score,
    String mode = 'classic',
    String? opponent,
  }) async {
    final res = await _client.post(
      _uri('/api/games'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'userId': userId,
        'score': score,
        'mode': mode,
        if (opponent != null) 'opponent': opponent,
      }),
    );
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    throw Exception('Record game failed: ${res.statusCode} ${res.body}');
  }
}
