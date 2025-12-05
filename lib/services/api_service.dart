import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/message.dart';

class ApiService {
  static const String baseUrl = 'https://your-api.com'; // <-- change to your backend

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  static Future<void> saveUserId(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('userId', userId);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('userId');
  }

  static Map<String, String> _authHeaders(String? token) {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (token != null) headers['Authorization'] = 'Bearer $token';
    return headers;
  }

  static Future<bool> register(String name, String email, String password) async {
    final url = Uri.parse('$baseUrl/register');
    final res = await http.post(url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'email': email, 'password': password}));
    return res.statusCode == 200 || res.statusCode == 201;
  }

  static Future<bool> login(String email, String password) async {
    final url = Uri.parse('$baseUrl/login');
    final res = await http.post(url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}));

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final token = data['token'] as String?;
      final userId = data['user']['id'] as int?;
      if (token != null && userId != null) {
        await saveToken(token);
        await saveUserId(userId);
        return true;
      }
    }
    return false;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('userId');
  }

  static Future<List<Map<String, dynamic>>> getConversations() async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl/conversations');
    final res = await http.get(url, headers: _authHeaders(token));
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return List<Map<String, dynamic>>.from(data as List);
    } else {
      throw Exception('Failed to load conversations');
    }
  }

  static Future<List<Message>> getMessages(int conversationId) async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl/messages?conversation_id=$conversationId');
    final res = await http.get(url, headers: _authHeaders(token));
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final list = data is Map && data['messages'] != null ? data['messages'] : data;
      return List<Map<String, dynamic>>.from(list).map((m) => Message.fromJson(m)).toList();
    } else {
      throw Exception('Failed to load messages');
    }
  }

  static Future<bool> sendMessage(int conversationId, String message) async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl/messages/send');
    final res = await http.post(url,
        headers: _authHeaders(token),
        body: jsonEncode({'conversation_id': conversationId, 'message': message}));
    return res.statusCode == 200 || res.statusCode == 201;
  }
}
