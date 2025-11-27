import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/restaurant_model.dart';

class ApiService {
  static const base = 'https://restaurant-api.dicoding.dev';

  Future<List<Restaurant>> fetchRestaurantList() async {
    final url = Uri.parse('$base/list');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      final list = data['restaurants'] as List<dynamic>;
      return list.map((e) => Restaurant.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      throw Exception('Failed to load restaurants');
    }
  }

  Future<Restaurant> fetchRestaurantDetail(String id) async {
    final url = Uri.parse('$base/detail/$id');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      final resto = data['restaurant'] as Map<String, dynamic>;
      return Restaurant.fromJson(resto);
    } else {
      throw Exception('Failed to load restaurant detail');
    }
  }

  // Fungsi BARU: Mengirim review dan mengembalikan daftar review yang diperbarui
  Future<List<Map<String, String?>>> postReview(
    String id,
    String name,
    String review,
  ) async {
    final url = Uri.parse('$base/review');
    final res = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'id': id,
        'name': name,
        'review': review,
      }),
    );

    if (res.statusCode == 200 || res.statusCode == 201) {
      final data = json.decode(res.body);
      if (data['error'] == false) {
        final List<dynamic> reviews = data['customerReviews'];
        // Mengubah List<dynamic> menjadi List<Map<String, String?>>
        return reviews.map((r) => Map<String, String?>.from(r as Map)).toList();
      } else {
        throw Exception(data['message'] ?? 'Failed to post review');
      }
    } else {
      throw Exception('Failed to post review. Status: ${res.statusCode}');
    }
  }

  Future<List<Restaurant>> search(String query) async {
    final url = Uri.parse('$base/search?q=$query');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      final list = data['restaurants'] as List<dynamic>;
      return list.map((e) => Restaurant.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      throw Exception('Failed to search restaurants');
    }
  }
}