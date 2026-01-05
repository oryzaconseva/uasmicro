import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nimController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _waController = TextEditingController();
  
  bool _isLoading = false;

  void _register() async {
    if (_nimController.text.isEmpty || _nameController.text.isEmpty || 
        _passwordController.text.isEmpty || _waController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Semua data harus diisi!")));
      return;
    }

    setState(() => _isLoading = true);

    final authService = AuthService();
    bool success = await authService.register(
      _nimController.text, 
      _nameController.text, 
      _passwordController.text, 
      _waController.text
    );

    setState(() => _isLoading = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.green, content: Text("Registrasi Berhasil! Silakan Login.")));
      Navigator.pop(context); 
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Registrasi Gagal! NIM mungkin sudah ada.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F7FA),
      body: Stack(
        children: [
          Container(
            height: 350,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2962FF), Color(0xFF448AFF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(bottomLeft: Radius.circular(60)),
            ),
             child: Container(
               width: double.infinity,
               padding: EdgeInsets.only(top: 80, left: 30),
               child: Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   Text("Buat Akun Baru", style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                   Text("Bergabung dengan Found-IT PNP", style: GoogleFonts.poppins(fontSize: 14, color: Colors.white70)),
                 ],
               ),
             ),
          ),
          
          Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  SizedBox(height: 160), 
                  Container(
                    padding: EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: Offset(0, 10)),
                      ],
                    ),
                    child: Column(
                      children: [
                        _buildTextField(_nimController, "NIM", Icons.badge),
                        SizedBox(height: 16),
                        _buildTextField(_nameController, "Nama Lengkap", Icons.person),
                        SizedBox(height: 16),
                        _buildTextField(_waController, "No. WhatsApp", Icons.phone),
                        SizedBox(height: 16),
                        _buildTextField(_passwordController, "Password", Icons.lock, isPassword: true),
                        SizedBox(height: 30),

                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: _isLoading
                            ? Center(child: CircularProgressIndicator())
                            : ElevatedButton(
                                onPressed: _register,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Color(0xFF2962FF),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  elevation: 5,
                                ),
                                child: Text("DAFTAR AKUN", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white)),
                              ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 30),
                  Text("Sudah punya akun?", style: GoogleFonts.poppins(color: Colors.grey)),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text("Login di sini", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Color(0xFF2962FF))),
                  ),
                  SizedBox(height: 30),
                ],
              ),
            ),
          ),

          Positioned(
            top: 50,
            left: 20,
            child: SafeArea( 
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2), 
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon, {bool isPassword = false}) {
    return Container(
      decoration: BoxDecoration(
        color: Color(0xFFF4F6F8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: Colors.blueAccent),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        ),
      ),
    );
  }
}