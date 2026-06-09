import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/siswa_viewmodel.dart';
import '../models/siswa_model.dart';
import 'package:google_fonts/google_fonts.dart';

class FormSiswaScreen extends StatefulWidget {
  const FormSiswaScreen({super.key});

  @override
  State<FormSiswaScreen> createState() => _FormSiswaScreenState();
}

class _FormSiswaScreenState extends State<FormSiswaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _kelasController = TextEditingController();
  final _nisController = TextEditingController();
  Siswa? _editSiswa;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Siswa && _editSiswa == null) {
      _editSiswa = args;
      _namaController.text = args.nama;
      _kelasController.text = args.kelas;
      _nisController.text = args.nis;
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<SiswaViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(_editSiswa == null ? 'Registrasi Siswa Baru' : 'Perbarui Data Siswa'),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              color: const Color(0xFFF9F9FF),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Formulir Akademik',
                    style: GoogleFonts.lexend(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF1A56DB)),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _editSiswa == null ? 'Masukkan data lengkap siswa untuk pendaftaran.' : 'Lakukan perubahan pada data siswa yang dipilih.',
                    style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF434654)),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFieldHeader('NAMA LENGKAP', Icons.person_outline),
                    TextFormField(
                      controller: _namaController,
                      decoration: const InputDecoration(hintText: 'Nama sesuai dokumen resmi'),
                      validator: (value) => value!.isEmpty ? 'Nama wajib diisi' : null,
                    ),
                    const SizedBox(height: 24),
                    _buildFieldHeader('NOMOR INDUK SISWA (NIS)', Icons.badge_outlined),
                    TextFormField(
                      controller: _nisController,
                      decoration: const InputDecoration(hintText: 'Masukkan 8 digit NIS'),
                      keyboardType: TextInputType.number,
                      validator: (value) => value!.isEmpty ? 'NIS wajib diisi' : null,
                    ),
                    const SizedBox(height: 24),
                    _buildFieldHeader('KELAS / TINGKAT', Icons.class_outlined),
                    TextFormField(
                      controller: _kelasController,
                      decoration: const InputDecoration(hintText: 'Contoh: X IPA 1 atau XII RPL 2'),
                      validator: (value) => value!.isEmpty ? 'Kelas wajib diisi' : null,
                    ),
                    const SizedBox(height: 48),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 56,
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              style: OutlinedButton.styleFrom(
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                side: const BorderSide(color: Color(0xFFD1D5DB)),
                              ),
                              child: Text('BATAL', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: const Color(0xFF434654))),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 2,
                          child: SizedBox(
                            height: 56,
                            child: ElevatedButton(
                              onPressed: viewModel.isLoading ? null : _submit,
                              child: viewModel.isLoading
                                  ? const Center(child: SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)))
                                  : Text(
                                      _editSiswa == null ? 'SIMPAN DATA' : 'UBAH',
                                      textAlign: TextAlign.center,
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 2),
      child: Row(
        children: [
          Icon(icon, size: 16, color: const Color(0xFF1A56DB)),
          const SizedBox(width: 8),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.1,
              color: const Color(0xFF434654),
            ),
          ),
        ],
      ),
    );
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      final viewModel = context.read<SiswaViewModel>();
      final siswa = Siswa(
        nama: _namaController.text,
        kelas: _kelasController.text,
        nis: _nisController.text,
      );

      bool success;
      if (_editSiswa == null) {
        success = await viewModel.addSiswa(siswa);
      } else {
        success = await viewModel.updateSiswa(_editSiswa!.id!, siswa);
      }

      if (success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_editSiswa == null ? 'Siswa berhasil didaftarkan' : 'Data siswa berhasil diperbarui'),
              backgroundColor: const Color(0xFF0E9F6E),
              behavior: SnackBarBehavior.floating,
            ),
          );
          Navigator.pop(context);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(viewModel.errorMessage ?? 'Gagal memproses data')),
          );
        }
      }
    }
  }
}
