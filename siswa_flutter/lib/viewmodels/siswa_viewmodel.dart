import 'package:flutter/material.dart';
import '../models/siswa_model.dart';
import '../services/api_service.dart';

class SiswaViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Siswa> _allSiswa = [];
  List<Siswa> _filteredSiswa = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Siswa> get listSiswa => _filteredSiswa;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchSiswa() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _allSiswa = await _apiService.getAllSiswa();
      _filteredSiswa = _allSiswa;
    } catch (e) {
      _errorMessage = 'Gagal memuat data: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void searchSiswa(String query) {
    if (query.isEmpty) {
      _filteredSiswa = _allSiswa;
    } else {
      _filteredSiswa = _allSiswa.where((s) {
        return s.nama.toLowerCase().contains(query.toLowerCase()) ||
               s.nis.toLowerCase().contains(query.toLowerCase());
      }).toList();
    }
    notifyListeners();
  }

  Future<bool> addSiswa(Siswa siswa) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _apiService.addSiswa(siswa);
      await fetchSiswa();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menambah data: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateSiswa(int id, Siswa siswa) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _apiService.updateSiswa(id, siswa);
      await fetchSiswa();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal memperbarui data: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteSiswa(int id) async {
    try {
      await _apiService.deleteSiswa(id);
      await fetchSiswa();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus data: ${e.toString()}';
      return false;
    }
  }
}
