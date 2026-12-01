
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/mahasiswa.dart';
import '../services/akademik_service.dart';

class FormMahasiswaScreen extends StatefulWidget {
  final Mahasiswa? mahasiswaEdit;

  const FormMahasiswaScreen({
    super.key,
    this.mahasiswaEdit,
  });

  @override
  State<FormMahasiswaScreen> createState() =>
      _FormMahasiswaScreenState();
}

class _FormMahasiswaScreenState extends State<FormMahasiswaScreen> {
  final _formKey = GlobalKey<FormState>();

  final _namaCtrl = TextEditingController();
  final _nimCtrl = TextEditingController();
  final _prodiCtrl = TextEditingController();
  final _semCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _ipkCtrl = TextEditingController();

  bool get _isEdit => widget.mahasiswaEdit != null;

  @override
  void initState() {
    super.initState();

    if (_isEdit) {
      final m = widget.mahasiswaEdit!;
      _namaCtrl.text = m.nama;
      _nimCtrl.text = m.nim;
      _prodiCtrl.text = m.prodi;
      _semCtrl.text = m.semester.toString();
      _emailCtrl.text = m.email;
      _ipkCtrl.text = m.ipk.toStringAsFixed(2);
    } else {
      _prodiCtrl.text = 'Sistem Informasi';
      _semCtrl.text = '1';
      _ipkCtrl.text = '0.00';
    }
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _nimCtrl.dispose();
    _prodiCtrl.dispose();
    _semCtrl.dispose();
    _emailCtrl.dispose();
    _ipkCtrl.dispose();
    super.dispose();
  }

  String? _validasiIpk(String? nilai) {
    final angka = double.tryParse(
      (nilai ?? '').trim().replaceAll(',', '.'),
    );

    if (angka == null) {
      return 'IPK wajib diisi dengan angka';
    }

    if (angka < 0 || angka > 4) {
      return 'IPK harus antara 0.00 sampai 4.00';
    }

    return null;
  }

  void _simpan() {
    if (!_formKey.currentState!.validate()) return;

    final hasil = Mahasiswa(
      id: _isEdit
          ? widget.mahasiswaEdit!.id
          : 'M${DateTime.now().millisecondsSinceEpoch}',
      nama: _namaCtrl.text.trim(),
      nim: _nimCtrl.text.trim(),
      prodi: _prodiCtrl.text.trim(),
      semester: int.parse(_semCtrl.text.trim()),
      email: _emailCtrl.text.trim(),
      ipk: double.parse(
        _ipkCtrl.text.trim().replaceAll(',', '.'),
      ),
    );

    Navigator.pop(context, hasil);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEdit ? 'Edit Mahasiswa' : 'Tambah Mahasiswa',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _namaCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: AkademikService.validasiNama,
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: _nimCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                decoration: const InputDecoration(
                  labelText: 'NIM',
                  prefixIcon: Icon(Icons.badge),
                  border: OutlineInputBorder(),
                ),
                validator: AkademikService.validasiNim,
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: _prodiCtrl,
                decoration: const InputDecoration(
                  labelText: 'Program Studi',
                  prefixIcon: Icon(Icons.school),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Program studi wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: _semCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                decoration: const InputDecoration(
                  labelText: 'Semester (1-14)',
                  prefixIcon: Icon(Icons.calendar_month),
                  border: OutlineInputBorder(),
                ),
                validator: AkademikService.validasiSemester,
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: _ipkCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                    RegExp(r'[0-9.,]'),
                  ),
                ],
                decoration: const InputDecoration(
                  labelText: 'IPK (0.00 - 4.00)',
                  prefixIcon: Icon(Icons.grade),
                  border: OutlineInputBorder(),
                  hintText: 'Contoh: 3.75',
                ),
                validator: _validasiIpk,
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email Kampus',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                validator: AkademikService.validasiEmail,
              ),
              const SizedBox(height: 24),

              FilledButton.icon(
                onPressed: _simpan,
                icon: const Icon(Icons.save),
                label: Text(
                  _isEdit ? 'Simpan Perubahan' : 'Simpan Mahasiswa',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
