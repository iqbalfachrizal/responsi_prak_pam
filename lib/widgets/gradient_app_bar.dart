import 'package:flutter/material.dart';

class GradientAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget title;
  final List<Widget>? actions;
  const GradientAppBar({required this.title, this.actions});

  // Definisikan warna biru elegan
  static const Color primaryColor = Color(0xFF1E88E5); 
  static const Color primaryLightColor = Color(0xFF42A5F5); // Biru yang sedikit lebih terang

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: title,
      actions: actions,
      // Pastikan ikon dan teks di AppBar berwarna putih agar terbaca
      foregroundColor: Colors.white, 
      iconTheme: IconThemeData(color: Colors.white), 
      
      flexibleSpace: Container(
        decoration: BoxDecoration(
          // PERUBAHAN: Mengganti gradien dari Oranye menjadi Biru
          gradient: LinearGradient(
            colors: [primaryColor, primaryLightColor], // Gradien dari biru tua ke biru muda
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);
}