import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'theme.dart';

class AddSiswaPage extends StatefulWidget {
  @override
  _AddSiswaPageState createState() => _AddSiswaPageState();
}

class _AddSiswaPageState extends State<AddSiswaPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _kelasController = TextEditingController();
  final TextEditingController _nisController = TextEditingController();
  
  bool _isLoading = false;

  Future<void> _simpanSiswa() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse('http://localhost:3000/api/siswa'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'nama': _namaController.text,
          'kelas': _kelasController.text,
          'nis': _nisController.text,
        }),
      );

      if (response.statusCode == 200) {
        // Berhasil simpan
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Berhasil menambahkan siswa!"),
            backgroundColor: GlacierTheme.success,
          ),
        );
        Navigator.pop(context, true); // kembali dan beri tanda harus refresh
      } else {
        throw Exception("Gagal menyimpan data");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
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
          "Tambah Siswa",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        iconTheme: IconThemeData(color: GlacierTheme.primary),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24.0),
          child: GlassCard(
            padding: EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    "Informasi Siswa",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 24),
                  
                  // NAMA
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
                  
                  // KELAS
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
                  
                  // NIS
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
                  
                  // TOMBOL SIMPAN
                  ElevatedButton(
                    onPressed: _isLoading ? null : _simpanSiswa,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: GlacierTheme.primary,
                      foregroundColor: GlacierTheme.background,
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 4,
                      shadowColor: GlacierTheme.primary.withOpacity(0.5),
                    ),
                    child: _isLoading
                        ? SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: GlacierTheme.background,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            "Simpan Data",
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
