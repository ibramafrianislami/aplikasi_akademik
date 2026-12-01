
import 'package:flutter/material.dart';

import '../models/mahasiswa.dart';
import '../models/mata_kuliah.dart';
import '../services/akademik_service.dart';
import '../services/database_helper.dart';
import 'detail_mahasiswa_screen.dart';
import 'form_mahasiswa_screen.dart';
import 'form_mata_kuliah_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<Mahasiswa> _mahasiswa = [];
  List<MataKuliah> _mataKuliah = [];

  bool _loading = true;
  int _tab = 0;

  String _searchMahasiswa = '';
  String _searchMk = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (mounted) setState(() => _loading = true);

    try {
      var dataMhs = await _db.getAllMahasiswa();
      var dataMk = await _db.getAllMataKuliah();

      if (dataMhs.isEmpty) {
        for (final item in AkademikService.ambilDataAwalMahasiswa()) {
          await _db.insertMahasiswa(item);
        }
        dataMhs = await _db.getAllMahasiswa();
      }

      if (dataMk.isEmpty) {
        for (final item in AkademikService.ambilDataAwalMataKuliah()) {
          await _db.insertMataKuliah(item);
        }
        dataMk = await _db.getAllMataKuliah();
      }

      if (!mounted) return;

      setState(() {
        _mahasiswa = dataMhs;
        _mataKuliah = dataMk;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      _pesan('Gagal memuat data: $e', error: true);
    }
  }

  void _pesan(String pesan, {bool error = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor: error ? Colors.red : Colors.green,
      ),
    );
  }

  // ================= MAHASISWA =================

  Future<void> _tambahMahasiswa() async {
    final hasil = await Navigator.push<Mahasiswa>(
      context,
      MaterialPageRoute(
        builder: (_) => const FormMahasiswaScreen(),
      ),
    );

    if (hasil == null || !mounted) return;

    try {
      await _db.insertMahasiswa(hasil);
      await _loadData();
      _pesan('Mahasiswa berhasil ditambahkan');
    } catch (e) {
      _pesan('Gagal menambahkan mahasiswa: $e', error: true);
    }
  }

  Future<void> _editMahasiswa(Mahasiswa mhs) async {
    final hasil = await Navigator.push<Mahasiswa>(
      context,
      MaterialPageRoute(
        builder: (_) => FormMahasiswaScreen(
          mahasiswaEdit: mhs,
        ),
      ),
    );

    if (hasil == null || !mounted) return;

    try {
      await _db.updateMahasiswa(hasil);
      await _loadData();
      _pesan('Data mahasiswa berhasil diperbarui');
    } catch (e) {
      _pesan('Gagal memperbarui mahasiswa: $e', error: true);
    }
  }

  Future<void> _hapusMahasiswa(Mahasiswa mhs) async {
    final setuju = await _konfirmasiHapus(
      judul: 'Hapus Mahasiswa',
      pesan: 'Hapus data ${mhs.nama}?',
    );

    if (setuju != true || !mounted) return;

    try {
      await _db.deleteMahasiswa(mhs.id);
      await _loadData();
      _pesan('Mahasiswa berhasil dihapus');
    } catch (e) {
      _pesan('Gagal menghapus mahasiswa: $e', error: true);
    }
  }

  void _detailMahasiswa(Mahasiswa mhs) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailMahasiswaScreen(
          mahasiswa: mhs,
        ),
      ),
    );
  }

  // ================= MATA KULIAH =================

  Future<void> _tambahMk() async {
    final hasil = await Navigator.push<MataKuliah>(
      context,
      MaterialPageRoute(
        builder: (_) => const FormMataKuliahScreen(),
      ),
    );

    if (hasil == null || !mounted) return;

    try {
      await _db.insertMataKuliah(hasil);
      await _loadData();
      _pesan('Mata kuliah berhasil ditambahkan');
    } catch (e) {
      _pesan('Gagal menambahkan mata kuliah: $e', error: true);
    }
  }

  Future<void> _editMk(MataKuliah mk) async {
    final hasil = await Navigator.push<MataKuliah>(
      context,
      MaterialPageRoute(
        builder: (_) => FormMataKuliahScreen(
          mataKuliahEdit: mk,
        ),
      ),
    );

    if (hasil == null || !mounted) return;

    try {
      await _db.updateMataKuliah(hasil);
      await _loadData();
      _pesan('Mata kuliah berhasil diperbarui');
    } catch (e) {
      _pesan('Gagal memperbarui mata kuliah: $e', error: true);
    }
  }

  Future<void> _hapusMk(MataKuliah mk) async {
    final setuju = await _konfirmasiHapus(
      judul: 'Hapus Mata Kuliah',
      pesan: 'Hapus ${mk.namaMk}?',
    );

    if (setuju != true || !mounted) return;

    try {
      await _db.deleteMataKuliah(mk.id);
      await _loadData();
      _pesan('Mata kuliah berhasil dihapus');
    } catch (e) {
      _pesan('Gagal menghapus mata kuliah: $e', error: true);
    }
  }

  // ================= KONFIRMASI =================

  Future<bool?> _konfirmasiHapus({
    required String judul,
    required String pesan,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(judul),
        content: Text(pesan),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  // ================= WIDGET =================

  Widget _searchField({
    required String hint,
    required ValueChanged<String> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        onChanged: onChanged,
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search),
          hintText: hint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _ringkasan({
    required String judul,
    required String angka,
    required IconData icon,
    required Color warna,
  }) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Column(
            children: [
              Icon(icon, size: 30, color: warna),
              const SizedBox(height: 8),
              Text(
                angka,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(judul),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyState(String pesan) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.folder_open,
            size: 60,
            color: Colors.grey,
          ),
          const SizedBox(height: 12),
          Text(pesan),
        ],
      ),
    );
  }

  Widget _tabMahasiswa() {
    final filtered = _mahasiswa.where((m) {
      final q = _searchMahasiswa.toLowerCase();
      return m.nama.toLowerCase().contains(q) ||
          m.nim.toLowerCase().contains(q) ||
          m.prodi.toLowerCase().contains(q);
    }).toList();

    return Column(
      children: [
        Row(
          children: [
            _ringkasan(
              judul: 'Mahasiswa',
              angka: '${_mahasiswa.length}',
              icon: Icons.people,
              warna: Colors.blue,
            ),
            _ringkasan(
              judul: 'Database',
              angka: 'SQLite',
              icon: Icons.storage,
              warna: Colors.green,
            ),
          ],
        ),
        _searchField(
          hint: 'Cari nama, NIM, atau prodi...',
          onChanged: (v) => setState(() => _searchMahasiswa = v),
        ),
        Expanded(
          child: filtered.isEmpty
              ? _emptyState('Data mahasiswa tidak ditemukan')
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final m = filtered[index];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        onTap: () => _detailMahasiswa(m),
                        leading: CircleAvatar(
                          child: Text(
                            m.nama.isNotEmpty
                                ? m.nama[0].toUpperCase()
                                : '?',
                          ),
                        ),
                        title: Text(
                          m.nama,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          '${m.nim}\n${m.prodi} • Semester ${m.semester}',
                        ),
                        isThreeLine: true,
                        trailing: PopupMenuButton<String>(
                          onSelected: (v) {
                            if (v == 'edit') _editMahasiswa(m);
                            if (v == 'hapus') _hapusMahasiswa(m);
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(
                              value: 'edit',
                              child: Text('Edit'),
                            ),
                            PopupMenuItem(
                              value: 'hapus',
                              child: Text('Hapus'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _tabMataKuliah() {
    final totalSks = _mataKuliah.fold<int>(
      0,
      (total, mk) => total + mk.sks,
    );

    final filtered = _mataKuliah.where((mk) {
      final q = _searchMk.toLowerCase();
      return mk.kode.toLowerCase().contains(q) ||
          mk.namaMk.toLowerCase().contains(q);
    }).toList();

    return Column(
      children: [
        Row(
          children: [
            _ringkasan(
              judul: 'Mata Kuliah',
              angka: '${_mataKuliah.length}',
              icon: Icons.menu_book,
              warna: Colors.deepPurple,
            ),
            _ringkasan(
              judul: 'Total SKS',
              angka: '$totalSks',
              icon: Icons.school,
              warna: Colors.orange,
            ),
          ],
        ),
        _searchField(
          hint: 'Cari kode atau nama mata kuliah...',
          onChanged: (v) => setState(() => _searchMk = v),
        ),
        Expanded(
          child: filtered.isEmpty
              ? _emptyState('Mata kuliah tidak ditemukan')
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final mk = filtered[index];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text('${mk.sks}'),
                        ),
                        title: Text(
                          mk.namaMk,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          '${mk.kode} • ${mk.sks} SKS\n'
                          'Semester ${mk.semester}',
                        ),
                        isThreeLine: true,
                        trailing: PopupMenuButton<String>(
                          onSelected: (v) {
                            if (v == 'edit') _editMk(mk);
                            if (v == 'hapus') _hapusMk(mk);
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(
                              value: 'edit',
                              child: Text('Edit'),
                            ),
                            PopupMenuItem(
                              value: 'hapus',
                              child: Text('Hapus'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Akademik SQLite',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: _loading ? null : _loadData,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _tab == 0
              ? _tabMahasiswa()
              : _tabMataKuliah(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _loading
            ? null
            : _tab == 0
                ? _tambahMahasiswa
                : _tambahMk,
        icon: const Icon(Icons.add),
        label: Text(
          _tab == 0 ? 'Tambah Mahasiswa' : 'Tambah Mata Kuliah',
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) {
          setState(() => _tab = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Mahasiswa',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Mata Kuliah',
          ),
        ],
      ),
    );
  }
}
