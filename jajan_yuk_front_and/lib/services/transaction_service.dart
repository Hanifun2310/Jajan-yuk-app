import 'dart:convert'; // Untuk mengubah teks JSON jadi data
import 'package:http/http.dart' as http; // Untuk koneksi internet
import '../models/transaction_model.dart'; // Import Model yang baru saja kamu buat

class TransactionService {
  // PENTING:
  // Jika pakai Emulator Android, gunakan 10.0.2.2
  // Jika pakai HP asli (kabel data), gunakan IP Laptop (misal 192.168.1.5)
  // Port 8000 adalah port standar 'php artisan serve'
  final String baseUrl = 'http://10.0.2.2:8000/api/transactions';

  // 1. Fungsi Ambil Data (GET)
  Future<List<TransactionModel>> getTransactions() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));

      // Jika server menjawab OK (200)
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        final List<dynamic> data = jsonResponse['data'];

        // Ubah setiap data JSON menjadi TransactionModel
        return data.map((item) => TransactionModel.fromJson(item)).toList();
      } else {
        throw Exception('Gagal ambil data. Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error koneksi: $e');
    }
  }

  // 3. Fungsi Tambah Data (POST)
  // Mengembalikan String null jika BERHASIL.
  // Mengembalikan Pesan Error jika GAGAL.
  Future<String?> addTransaction(
    String title,
    double amount,
    String date,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'Content-Type':
              'application/json', // Memberitahu server kita kirim JSON
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'title': title,
          'amount': amount,
          'transaction_date': date,
        }),
      );

      // Jika berhasil disimpan (201 Created)
      if (response.statusCode == 201) {
        return null; // Sukses / Tidak ada error
      } else {
        return 'Gagal upload (${response.statusCode}): ${response.body}';
      }
    } catch (e) {
      return 'Error koneksi: $e';
    }
  }

  // 5. Fungsi Update Data (PUT)
  // Mengembalikan String null jika BERHASIL.
  // Mengembalikan Pesan Error jika GAGAL.
  Future<String?> updateTransaction(
    int id,
    String title,
    double amount,
    String date,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'title': title,
          'amount': amount,
          'transaction_date': date,
        }),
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

  // 4. Fungsi Hapus Data (DELETE)
  Future<bool> deleteTransaction(int id) async {
    final url = '$baseUrl/$id';
    print('Deleting transaction at: $url'); // Debugging URL

    try {
      final response = await http
          .delete(Uri.parse(url), headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 10)); // Timeout 10 detik

      print('Response Status: ${response.statusCode}'); // Debugging Status

      if (response.statusCode == 200 || response.statusCode == 204) {
        return true;
      } else {
        print('Gagal hapus (${response.statusCode}): ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error delete: $e');
      return false;
    }
  }
}
