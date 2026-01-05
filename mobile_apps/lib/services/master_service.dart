import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/location.dart';
import '../models/category.dart';

class MasterService {
  final String baseUrl = "http://localhost:2001/api"; 

  Future<List<Location>> getLocations() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/locations"));
      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        List<dynamic> data = jsonResponse['data'];
        return data.map((e) => Location.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      print("Error Locations: $e");
      return [];
    }
  }

  Future<List<Category>> getCategories() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/categories"));
      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        List<dynamic> data = jsonResponse['data'];
        return data.map((e) => Category.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      print("Error Categories: $e");
      return [];
    }
  }
}