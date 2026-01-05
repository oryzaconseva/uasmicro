import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  final String baseUrl = "http://localhost:1001"; 

  Future<bool> login(String nim, String password) async {
    final url = Uri.parse("$baseUrl/login");
    
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "nim": nim,
          "password": password
        }),
      );

      print("Respon Login: ${response.body}"); 

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
      
        Map<String, dynamic> userData = body['data'] ?? {};
        
        String userId = userData['id']?.toString() ?? "0";
        String userName = userData['name'] ?? "User";

        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_id', userId);
        await prefs.setString('user_name', userName);
        await prefs.setString('token', "dummy_token"); 
        
        return true; 
      } else {
        return false; 
      }
    } catch (e) {
      print("Error Login: $e");
      return false;
    }
  }

  Future<bool> register(String nim, String name, String password, String wa) async {
    final url = Uri.parse("$baseUrl/register");

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "nim": nim,
          "name": name,
          "password": password,
          "whatsapp": wa
        }),
      );

      return response.statusCode == 201;
    } catch (e) {
      print("Error Register: $e");
      return false;
    }
  }

  Future<void> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear(); 
  }
}