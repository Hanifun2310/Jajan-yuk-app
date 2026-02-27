import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/profile_model.dart';

class ProfileService {
  final String baseUrl = 'http://10.0.2.2:8000/api/profile';

  // 1. Ambil Data Profil (GET)
  Future<ProfileModel?> getProfile() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        return ProfileModel.fromJson(jsonResponse['data']);
      } else {
        print('Gagal load profil: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error get profile: $e');
      return null;
    }
  }

  // 2. Update Data Profil (POST)
  Future<String?> updateProfile(String name, String email, String bio) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'name': name, 'email': email, 'bio': bio}),
      );

      if (response.statusCode == 200) {
        return null; // Sukses
      } else {
        return 'Gagal update (${response.statusCode}): ${response.body}';
      }
    } catch (e) {
      return 'Error koneksi update profile: $e';
    }
  }
}
