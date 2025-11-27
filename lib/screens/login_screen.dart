import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/shared_prefs_util.dart';
import '../utils/hasher_util.dart';

class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

enum AuthMode { login, register }

class _LoginScreenState extends State<LoginScreen> {
  AuthMode _mode = AuthMode.login;
  final _formKey = GlobalKey<FormState>();
  final _usernameCtl = TextEditingController();
  final _passwordCtl = TextEditingController();
  final _confirmCtl = TextEditingController();
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _usernameCtl.dispose();
    _passwordCtl.dispose();
    _confirmCtl.dispose();
    super.dispose();
  }

  Future<void> _doLogin() async {
    if (!_formKey.currentState!.validate()) return;
    final prefs = await SharedPreferences.getInstance();
    final storedUser = prefs.getString(SharedPrefsUtil.kUsername);
    final storedHash = prefs.getString(SharedPrefsUtil.kPasswordHash);

    final inputHash = HasherUtil.hashPassword(_passwordCtl.text.trim());
    if (storedUser == _usernameCtl.text.trim() && storedHash == inputHash) {
      await prefs.setBool(SharedPrefsUtil.kIsLogged, true);
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      setState(() {
        _error = 'Username atau password salah';
      });
    }
  }

  Future<void> _doRegister() async {
    if (!_formKey.currentState!.validate()) return;
    final prefs = await SharedPreferences.getInstance();
    final username = _usernameCtl.text.trim();
    final passwordHash = HasherUtil.hashPassword(_passwordCtl.text.trim());
    await prefs.setString(SharedPrefsUtil.kUsername, username);
    await prefs.setString(SharedPrefsUtil.kPasswordHash, passwordHash);
    await prefs.setBool(SharedPrefsUtil.kIsLogged, true);
    Navigator.pushReplacementNamed(context, '/home');
  }

  // PERUBAHAN: Menyederhanakan InputDecoration
  InputDecoration _input(String label) {
    // Menggunakan warna primer yang lebih gelap (seperti biru tua atau hitam)
    // dan menghilangkan background fill serta border yang terlalu tebal.
    const Color primaryColor = Color(0xFF1E88E5); // Warna Biru Elegan
    
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.grey.shade600),
      contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade400, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: primaryColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.red, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF1E88E5); // Warna Biru Elegan
    
    return Scaffold(
      backgroundColor: Colors.white,

      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // PERUBAHAN: Menyederhanakan LOGO
              // Mengganti Container oranye menjadi Icon sederhana tanpa background berwarna
              Icon(
                Icons.restaurant_menu,
                size: 80,
                color: primaryColor, 
              ),
              
              SizedBox(height: 12),
              
              // Tambahkan nama aplikasi untuk estetika
              Text(
                'Restaurant App',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w300,
                  color: Colors.grey.shade600,
                ),
              ),

              SizedBox(height: 30),

              // ===== TITLE =====
              Text(
                _mode == AuthMode.login ? "Welcome Back" : "Create Account",
                style: TextStyle(
                  fontSize: 28, // Ukuran lebih besar
                  fontWeight: FontWeight.bold,
                  color: Colors.black87, // Warna gelap
                ),
              ),
              SizedBox(height: 8),
              Text(
                _mode == AuthMode.login
                    ? "Login untuk melanjutkan ke daftar restoran"
                    : "Daftar akun untuk memulai",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
              ),

              SizedBox(height: 30),

              // PERUBAHAN: Menghilangkan Card dan langsung Form
              // Card dihilangkan untuk kesan yang lebih ringan dan modern
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    if (_error != null)
                      Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50, // Warna lebih terang
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.red.shade200),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.error_outline, color: Colors.red),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _error!,
                                style: TextStyle(
                                  color: Colors.red.shade700,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    if (_error != null) SizedBox(height: 20),

                    // USERNAME
                    TextFormField(
                      controller: _usernameCtl,
                      decoration: _input("Username").copyWith(prefixIcon: Icon(Icons.person, color: Colors.grey)),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty)
                              ? 'Masukkan username'
                              : null,
                    ),
                    SizedBox(height: 16),

                    // PASSWORD
                    TextFormField(
                      controller: _passwordCtl,
                      obscureText: _obscure,
                      decoration: _input("Password").copyWith(
                        prefixIcon: Icon(Icons.lock, color: Colors.grey),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscure ? Icons.visibility_off : Icons.visibility,
                            color: Colors.grey.shade600,
                          ),
                          onPressed: () =>
                              setState(() => _obscure = !_obscure),
                        ),
                      ),
                      validator: (v) => (v == null || v.trim().length < 4)
                          ? 'Password minimal 4 karakter'
                          : null,
                    ),

                    // CONFIRM PASSWORD (REGISTER)
                    if (_mode == AuthMode.register) ...[
                      SizedBox(height: 16),
                      TextFormField(
                        controller: _confirmCtl,
                        obscureText: _obscure,
                        decoration: _input("Konfirmasi Password").copyWith(prefixIcon: Icon(Icons.lock, color: Colors.grey)),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Konfirmasi password';
                          }
                          if (v.trim() != _passwordCtl.text.trim()) {
                            return 'Password tidak sama';
                          }
                          return null;
                        },
                      ),
                    ],

                    SizedBox(height: 30),

                    // LOGIN / REGISTER BUTTON
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor, // Menggunakan Biru Elegan
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10), // Lebih kotak
                          ),
                          elevation: 0, // Mengurangi elevasi agar lebih flat/modern
                        ),
                        onPressed: _mode == AuthMode.login
                            ? _doLogin
                            : _doRegister,
                        child: Text(
                          _mode == AuthMode.login
                              ? 'Login'
                              : 'Register',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 20),

                    // SWITCH MODE
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _mode = _mode == AuthMode.login
                              ? AuthMode.register
                              : AuthMode.login;
                          _error = null;
                          // Clear confirm password when switching mode
                          if (_mode == AuthMode.login) {
                              _confirmCtl.clear(); 
                          }
                        });
                      },
                      child: Text(
                        _mode == AuthMode.login
                            ? 'Belum punya akun? Daftar Sekarang'
                            : 'Sudah punya akun? Login',
                        style: TextStyle(
                          color: primaryColor, // Menggunakan warna biru
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}