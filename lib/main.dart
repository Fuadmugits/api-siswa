import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'theme.dart';
import 'add_siswa.dart';
import 'edit_siswa.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sistem Manajemen Siswa',
      theme: GlacierTheme.themeData,
      home: SiswaPage(),
    );
  }
}

class SiswaPage extends StatefulWidget {
  @override
  _SiswaPageState createState() => _SiswaPageState();
}

class _SiswaPageState extends State<SiswaPage> {
  List siswa = [];
  int _selectedIndex = 0;
  bool isLoading = true;

  Future<void> getData() async {
    setState(() {
      isLoading = true;
    });
    try {
      final response = await http.get(
        Uri.parse('http://localhost:3000/api/siswa'),
      );

      if (response.statusCode == 200) {
        setState(() {
          siswa = json.decode(response.body);
        });
      }
    } catch (e) {
      print("Error fetching data: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    getData();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GlacierTheme.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: getData,
          color: GlacierTheme.primary,
          backgroundColor: GlacierTheme.surface,
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
            children: [
              // Header
              Text(
                "Glacier Students",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 24),

              // Stats Row
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildStatCard("Total Students", "1,284", Icons.trending_up, "+12% this month"),
                    SizedBox(width: 16),
                    _buildStatCard("Average GPA", "3.82", Icons.star, "Dean's List Honor"),
                    SizedBox(width: 16),
                    _buildStatCard("Active Clubs", "42", Icons.group, "85% participation"),
                  ],
                ),
              ),
              SizedBox(height: 32),

              // Section Title
              Text(
                "Active Directory",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 16),

              // Student List
              isLoading
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: CircularProgressIndicator(color: GlacierTheme.primary),
                      ),
                    )
                  : siswa.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32.0),
                            child: Text("Belum ada data siswa. Silakan klik + untuk menambah data.", 
                                style: TextStyle(color: GlacierTheme.onSurfaceVariant)),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: siswa.length,
                          itemBuilder: (context, index) {
                            return _buildStudentCard(siswa[index]);
                          },
                        ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddSiswaPage()),
          );
          if (result == true) {
            getData(); // Refresh daftar setelah tambah siswa
          }
        },
        backgroundColor: GlacierTheme.primary,
        child: Icon(Icons.add, color: GlacierTheme.background),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, String subtitle) {
    return GlassCard(
      width: 180,
      padding: EdgeInsets.all(16),
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: GlacierTheme.onSurfaceVariant, fontSize: 13)),
          SizedBox(height: 8),
          Text(value, style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Row(
            children: [
              Icon(icon, color: GlacierTheme.primary, size: 14),
              SizedBox(width: 4),
              Expanded(
                child: Text(
                  subtitle,
                  style: TextStyle(color: GlacierTheme.primary, fontSize: 11),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildStudentCard(dynamic studentData) {
    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => EditSiswaPage(studentData: studentData)),
        );
        if (result == true) {
          getData(); // Refresh daftar setelah edit/hapus
        }
      },
      child: GlassCard(
        padding: EdgeInsets.all(16),
        margin: EdgeInsets.only(bottom: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Avatar placeholder (glow effect)
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: GlacierTheme.surface,
                border: Border.all(color: GlacierTheme.primary.withOpacity(0.3), width: 1),
                boxShadow: [
                  BoxShadow(
                    color: GlacierTheme.primary.withOpacity(0.1),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  studentData['nama'].toString().substring(0, 1).toUpperCase(),
                  style: TextStyle(
                    color: GlacierTheme.primary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            SizedBox(width: 16),
            // Student Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    studentData['nama'],
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    "${studentData['kelas']} • NIS: ${studentData['nis']}",
                    style: TextStyle(
                      color: GlacierTheme.onSurfaceVariant,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: GlacierTheme.onSurfaceVariant.withOpacity(0.5)),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: GlacierTheme.background,
        border: Border(top: BorderSide(color: GlacierTheme.primary.withOpacity(0.1), width: 1)),
      ),
      child: BottomNavigationBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: GlacierTheme.primary,
        unselectedItemColor: GlacierTheme.onSurfaceVariant,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.people_outline), label: 'Directory'),
          BottomNavigationBarItem(icon: Icon(Icons.insert_chart_outlined), label: 'Stats'),
          BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), label: 'Settings'),
        ],
      ),
    );
  }
}