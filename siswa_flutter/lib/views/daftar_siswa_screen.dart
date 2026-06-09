import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/siswa_viewmodel.dart';
import '../models/siswa_model.dart';
import 'package:google_fonts/google_fonts.dart';

class DaftarSiswaScreen extends StatefulWidget {
  const DaftarSiswaScreen({super.key});

  @override
  State<DaftarSiswaScreen> createState() => _DaftarSiswaScreenState();
}

class _DaftarSiswaScreenState extends State<DaftarSiswaScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<SiswaViewModel>().fetchSiswa());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<SiswaViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Administrasi Siswa'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTopBanner(viewModel.listSiswa.length),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => viewModel.searchSiswa(value),
              decoration: InputDecoration(
                hintText: 'Cari nama atau NIS siswa...',
                prefixIcon: const Icon(Icons.search, color: Color(0xFF737686)),
                suffixIcon: _searchController.text.isNotEmpty 
                  ? IconButton(
                      icon: const Icon(Icons.clear), 
                      onPressed: () {
                        _searchController.clear();
                        viewModel.searchSiswa('');
                      }) 
                  : null,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
          Expanded(
            child: viewModel.isLoading
                ? const Center(child: CircularProgressIndicator())
                : viewModel.listSiswa.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        onRefresh: () => viewModel.fetchSiswa(),
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          itemCount: viewModel.listSiswa.length,
                          itemBuilder: (context, index) {
                            final siswa = viewModel.listSiswa[index];
                            return _buildEnhancedSiswaCard(context, viewModel, siswa);
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/form'),
        backgroundColor: const Color(0xFF1A56DB),
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text('TAMBAH SISWA', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Widget _buildTopBanner(int count) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A56DB), Color(0xFF1E429F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A56DB).withOpacity(0.25),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dashboard Akademik',
            style: GoogleFonts.lexend(color: Colors.white.withOpacity(0.9), fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            'Data Siswa Terdaftar',
            style: GoogleFonts.lexend(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$count Siswa',
              style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedSiswaCard(BuildContext context, SiswaViewModel viewModel, Siswa siswa) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF151C27).withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Navigator.pushNamed(context, '/detail', arguments: siswa),
          hoverColor: const Color(0xFFEBF5FF),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildAvatar(siswa.nama),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              siswa.nama,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.bold, 
                                fontSize: 18, 
                                color: const Color(0xFF151C27)
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _buildStatusBadge(siswa.kelas),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'NIS: ${siswa.nis}',
                        style: GoogleFonts.inter(
                          fontSize: 14, 
                          color: const Color(0xFF6B7280),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.more_vert, color: Color(0xFF737686), size: 20),
                  onPressed: () => _showActionSheet(context, viewModel, siswa),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(String name) {
    String initial = '?';
    if (name.trim().isNotEmpty) {
      initial = name.trim().substring(0, 1).toUpperCase();
    }
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: const Color(0xFFF0F3FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text(
          initial,
          style: GoogleFonts.lexend(
            color: const Color(0xFF1A56DB), 
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String kelas) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFE1EFFE),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        kelas,
        style: GoogleFonts.inter(
          color: const Color(0xFF1E429F), 
          fontWeight: FontWeight.w600, 
          fontSize: 11,
        ),
      ),
    );
  }

  void _showActionSheet(BuildContext context, SiswaViewModel viewModel, Siswa siswa) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            ListTile(
              leading: const Icon(Icons.visibility_outlined, color: Color(0xFF434654)),
              title: const Text('Lihat Detail'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/detail', arguments: siswa);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined, color: Color(0xFF434654)),
              title: const Text('Ubah Data'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/form', arguments: siswa);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Color(0xFFBA1A1A)),
              title: const Text('Hapus', style: TextStyle(color: Color(0xFFBA1A1A))),
              onTap: () {
                Navigator.pop(context);
                _confirmDelete(context, viewModel, siswa);
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off_rounded, size: 80, color: Color(0xFFE5E7EB)),
          const SizedBox(height: 16),
          Text('Data tidak ditemukan', style: GoogleFonts.lexend(fontSize: 18, color: const Color(0xFF737686))),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, SiswaViewModel viewModel, Siswa siswa) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Konfirmasi Hapus', style: GoogleFonts.lexend(fontWeight: FontWeight.bold)),
        content: Text('Apakah Anda yakin ingin menghapus data "${siswa.nama}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('BATAL')),
          ElevatedButton(
            onPressed: () async {
              await viewModel.deleteSiswa(siswa.id!);
              if (mounted) Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFBA1A1A)),
            child: const Text('YA, HAPUS'),
          ),
        ],
      ),
    );
  }
}
