import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/saving_model.dart';

class SavingService {
  final String baseUrl = 'http://10.0.2.2:8000/api/savings';

  // 1. Ambil List Tabungan (GET)
  Future<List<SavingModel>> getSavings() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        final List<dynamic> data = jsonResponse['data'];
        return data.map((item) => SavingModel.fromJson(item)).toList();
      } else {
        throw Exception('Gagal load savings: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error get savings: $e');
    }
  }

  // 2. Buat Tabungan Baru (POST)
  Future<String?> createSaving(String name, double targetAmount) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'name': name,
          'target_amount': targetAmount,
          'current_amount': 0, // Awal buat saldo 0
        }),
      );

      if (response.statusCode == 201) {
        return null; // Sukses
      } else {
        return 'Gagal buat (${response.statusCode}): ${response.body}';
      }
    } catch (e) {
      return 'Error koneksi create: $e';
    }
  }

  // 3. Masukkan Uang / Update Saldo (PUT)
  // Logic: kita kirim current_amount yg baru (saldo lama + setoran baru)
  Future<String?> updateSavingAmount(int id, double newTotalAmount) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'current_amount': newTotalAmount}),
      );

      if (response.statusCode == 200) {
        return null; // Sukses
      } else {
        return 'Gagal update (${response.statusCode}): ${response.body}';
      }
    } catch (e) {
      return 'Error koneksi update: $e';
    }
  }

  // 4. Hapus Tabungan (DELETE)
  Future<bool> deleteSaving(int id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/$id'));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
