import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/item.dart';

class ItemService {
  final String baseUrl = "http://localhost:3001";
  final String notifUrl = "http://localhost:4001"; 


  Future<List<Item>> getItems() async {
    final url = Uri.parse("$baseUrl/items");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        var rawData = jsonResponse['data'];

        if (rawData is List) {
          return rawData.map((item) => Item.fromJson(item)).toList();
        }
        return [];
      } else {
        throw Exception('Gagal ambil data barang');
      }
    } catch (e) {
      print("Error: $e");
      return [];
    }
  }

  Future<bool> addItem(int userId, String title, String desc, String type, int locId, int catId, String imageUrl) async {
    final url = Uri.parse("$baseUrl/items");
    
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "user_id": userId,
          "title": title,
          "description": desc,
          "type": type,        
          "location_id": locId,
          "category_id": catId,
          "image_url": imageUrl 
        }),
      );

      if (response.statusCode == 201) {
        _sendNotification(title, type); 
        return true;
      }
      
      return false;
    } catch (e) {
      print("Error Add Item: $e");
      return false;
    }
  }

  Future<bool> claimItem(int itemId) async {
    final url = Uri.parse("$baseUrl/items/$itemId/claim");
    try {
      final response = await http.put(url); 
      return response.statusCode == 200;
    } catch (e) {
      print("Error Claim: $e");
      return false;
    }
  }

  Future<void> _sendNotification(String title, String type) async {
    final url = Uri.parse("$notifUrl/notify");
    try {
      await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "title": title,
          "type": type
        }),
      );
      print("🔔 Sukses kirim trigger ke Notification Service (Port 4001)");
    } catch (e) {
     
      print("Gagal kirim notif: $e");
    }
  }
}