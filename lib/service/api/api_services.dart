import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:linkfood/models/meal_model.dart';

class ApiServices {
  static const String _baseUrl = "www.themealdb.com/api/json/v1/1/";

  Future<Meal> getMealByName(String name) async {
    try {
      final response = await http.get(
        Uri.parse("https://$_baseUrl/search.php?s=$name"),
      );
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final meals = json['meals'] as List<dynamic>?;
        if (meals == null || meals.isEmpty) {
          throw Exception("Data tidak ditemukan.");
        }
        return Meal.fromJson(meals.first as Map<String, dynamic>);
      } else {
        throw _handleHttpError(response.statusCode);
      }
    } catch (e) {
      throw Exception("Gagal memuat daftar makanan, Periksa Koneksi Anda");
    }
  }

  String _handleHttpError(int statusCode) {
    switch (statusCode) {
      case 400:
        return "Permintaan tidak valid. Coba lagi.";
      case 404:
        return "Data tidak ditemukan.";
      case 500:
        return "Terjadi kesalahan pada server. Silakan coba beberapa saat lagi.";
      default:
        return "Terjadi kesalahan (kode: $statusCode).";
    }
  }
}
