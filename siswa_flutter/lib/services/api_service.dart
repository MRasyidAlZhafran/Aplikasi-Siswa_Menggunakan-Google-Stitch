import 'package:dio/dio.dart';
import '../models/siswa_model.dart';

class ApiService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'http://localhost:3000', // Gunakan localhost untuk Web/Desktop
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));

  Future<List<Siswa>> getAllSiswa() async {
    try {
      final response = await _dio.get('/siswa');
      if (response.statusCode == 200) {
        return (response.data as List).map((e) => Siswa.fromJson(e)).toList();
      }
      throw Exception('Gagal mengambil data siswa');
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addSiswa(Siswa siswa) async {
    try {
      await _dio.post('/siswa', data: siswa.toJson());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateSiswa(int id, Siswa siswa) async {
    try {
      await _dio.put('/siswa/$id', data: siswa.toJson());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteSiswa(int id) async {
    try {
      await _dio.delete('/siswa/$id');
    } catch (e) {
      rethrow;
    }
  }
}
