
import 'package:flutter/material.dart';
import '../models/mahasiswa.dart';

class DetailMahasiswaScreen extends StatelessWidget {
  final Mahasiswa mahasiswa;

  const DetailMahasiswaScreen({
    super.key,
    required this.mahasiswa,
  });

  Widget _itemDetail(String label, String value, IconData icon) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: Icon(icon, color: Colors.blue),
        title: Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: Colors.grey,
          ),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Mahasiswa'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 12),
            const CircleAvatar(
              radius: 55,
              child: Icon(Icons.person, size: 60),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                mahasiswa.nama,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 20),
            _itemDetail('NIM', mahasiswa.nim, Icons.badge),
            _itemDetail('Nama', mahasiswa.nama, Icons.person),
            _itemDetail('Program Studi', mahasiswa.prodi, Icons.school),
            _itemDetail(
              'Semester',
              mahasiswa.semester.toString(),
              Icons.calendar_month,
            ),
            _itemDetail('Email', mahasiswa.email, Icons.email),
          ],
        ),
      ),
    );
  }
}
