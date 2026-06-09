import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'theme.dart';

class EditSiswaPage extends StatefulWidget {
  final Map<String, dynamic> studentData;

  const EditSiswaPage({Key? key, required this.studentData}) : super(key: key);

  @override
  _EditSiswaPageState createState() => _EditSiswaPageState();
}

class _EditSiswaPageState extends State<EditSiswaPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _namaController;
  late TextEditingController _kelasController;
  late TextEditingController _nisController;

  bool _isLoading = false;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: widget.studentData['nama']?.toString() ?? '');
    _kelasController = TextEditingController(text: widget.studentData['kelas']?.toString() ?? '');
    _nisController = TextEditingController(text: widget.studentData['nis']?.toString() ?? '');
  }

  Future<void> _updateSiswa() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final response = await http.put(
        Uri.parse('http://localhost:3000/api/siswa/${widget.studentData['id']}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'nama': _namaController.text,
          'kelas': _kelasController.text,
          'nis': _nisController.text,
        }),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Data berhasil diperbarui!"), backgroundColor: GlacierTheme.success),
        );
        Navigator.pop(context, true); // true = perbarui data
      } else {
        throw Exception("Gagal mengupdate data");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.redAccent),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _konfirmasiHapus() async {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: GlacierTheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Colors.redAccent.withOpacity(0.3)),
          ),
          title: Text("Konfirmasi Hapus", style: TextStyle(color: Colors.white)),
          content: Text("Apakah Anda yakin ingin menghapus data ${_namaController.text}?", style: TextStyle(color: GlacierTheme.onSurfaceVariant)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Batal", style: TextStyle(color: GlacierTheme.onSurfaceVariant)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Tutup dialog
                _hapusSiswa(); // Jalankan fungsi hapus
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              child: Text("Hapus", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _hapusSiswa() async {
    setState(() => _isDeleting = true);

    try {
      final response = await http.delete(
        Uri.parse('http://localhost:3000/api/siswa/${widget.studentData['id']}'),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Data berhasil dihapus!"), backgroundColor: GlacierTheme.success),
        );
        Navigator.pop(context, true); // true = perbarui data
      } else {
        throw Exception("Gagal menghapus data");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.redAccent),
      );
    } finally {
      setState(() => _isDeleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GlacierTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          "Edit Siswa",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        iconTheme: IconThemeData(color: GlacierTheme.primary),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GlassCard(
                padding: EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        "Ubah Informasi Siswa",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 24),
                      TextFormField(
                        controller: _namaController,
                        style: TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: "Nama Lengkap",
                          prefixIcon: Icon(Icons.person_outline, color: GlacierTheme.primary),
                        ),
                        validator: (value) => value!.isEmpty ? "Nama tidak boleh kosong" : null,
                      ),
                      SizedBox(height: 16),
                      TextFormField(
                        controller: _kelasController,
                        style: TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: "Kelas / Jurusan",
                          prefixIcon: Icon(Icons.school_outlined, color: GlacierTheme.primary),
                        ),
                        validator: (value) => value!.isEmpty ? "Kelas tidak boleh kosong" : null,
                      ),
                      SizedBox(height: 16),
                      TextFormField(
                        controller: _nisController,
                        style: TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: "NIS",
                          prefixIcon: Icon(Icons.badge_outlined, color: GlacierTheme.primary),
                        ),
                        validator: (value) => value!.isEmpty ? "NIS tidak boleh kosong" : null,
                      ),
                      SizedBox(height: 32),
                      ElevatedButton(
                        onPressed: _isLoading || _isDeleting ? null : _updateSiswa,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: GlacierTheme.primary,
                          foregroundColor: GlacierTheme.background,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: _isLoading
                            ? SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: GlacierTheme.background, strokeWidth: 2))
                            : Text("Simpan Perubahan", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 24),
              
              // TOMBOL HAPUS (Gaya Ghost/Outline)
              OutlinedButton.icon(
                onPressed: _isLoading || _isDeleting ? null : _konfirmasiHapus,
                icon: _isDeleting 
                    ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.redAccent, strokeWidth: 2)) 
                    : Icon(Icons.delete_outline, color: Colors.redAccent),
                label: Text("Hapus Siswa", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  side: BorderSide(color: Colors.redAccent.withOpacity(0.5), width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
