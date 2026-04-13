import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Cambia esta URL por la de tu servidor
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  static Future<void> saveUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user', jsonEncode(user));
  }

  static Future<Map<String, dynamic>?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString('user');
    if (str == null) return null;
    return jsonDecode(str);
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('user');
  }

  static Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode == 200) {
      await saveToken(data['token']);
      await saveUser(data['user']);
      return data;
    }
    throw Exception(data['message'] ?? 'Error al iniciar sesión');
  }

  static Future<void> logout() async {
    final token = await getToken();
    if (token != null) {
      await http.post(
        Uri.parse('$baseUrl/logout'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
    }
    await clearSession();
  }

  static Future<Map<String, dynamic>> getMarcajeHoy() async {
    final token = await getToken();
    final res = await http.get(
      Uri.parse('$baseUrl/marcaje/hoy'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception('Error al obtener marcaje');
  }

  static Future<Map<String, dynamic>> marcar(String tipo) async {
    final token = await getToken();
    final res = await http.post(
      Uri.parse('$baseUrl/marcaje/marcar'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({'tipo': tipo}),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode == 200) return data;
    throw Exception(data['message'] ?? 'Error al marcar');
  }

  static Future<Map<String, dynamic>> getHistorial({String? desde, String? hasta}) async {
    final token = await getToken();
    final params = <String, String>{};
    if (desde != null) params['desde'] = desde;
    if (hasta != null) params['hasta'] = hasta;

    final uri = Uri.parse('$baseUrl/marcaje/historial').replace(queryParameters: params);
    final res = await http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception('Error al obtener historial');
  }
}
