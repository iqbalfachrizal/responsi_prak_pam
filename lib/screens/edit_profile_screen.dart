import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/shared_prefs_util.dart';
import '../utils/hasher_util.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class EditProfileScreen extends StatefulWidget {
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtl = TextEditingController();
  final _passwordCtl = TextEditingController();
  bool _obscure = true;
  String? _photoPath;
  final picker = ImagePicker();

  static const Color primaryColor = Color(0xFF1E88E5);
  static const Color primaryLightColor = Color(0xFF64B5F6);

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  void _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    _usernameCtl.text = prefs.getString(SharedPrefsUtil.kUsername) ?? '';
    _photoPath = prefs.getString(SharedPrefsUtil.kPhotoPath);
    setState(() {});
  }

  Future<void> _pick(ImageSource source) async {
    final picked = await picker.pickImage(source: source, maxWidth: 900, maxHeight: 900);
    if (picked != null) {
      final file = File(picked.path);
      final docs = await getApplicationDocumentsDirectory();
      final filename = p.basename(picked.path);
      final saved = await file.copy('${docs.path}/$filename');
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(SharedPrefsUtil.kPhotoPath, saved.path);
      setState(() => _photoPath = saved.path);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final prefs = await SharedPreferences.getInstance();
    final newUsername = _usernameCtl.text.trim();
    await prefs.setString(SharedPrefsUtil.kUsername, newUsername);

    if (_passwordCtl.text.trim().isNotEmpty) {
      final hashed = HasherUtil.hashPassword(_passwordCtl.text.trim());
      await prefs.setString(SharedPrefsUtil.kPasswordHash, hashed);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Profil disimpan'))
    );
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _usernameCtl.dispose();
    _passwordCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 🔵 GRADIENT HEADER
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [primaryColor, primaryLightColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: Text('Edit Profil', style: TextStyle(color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        elevation: 0,
      ),

      // 🔥 BODY
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Card(
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                children: [

                  // 🟦 AVATAR ELEGAN DENGAN BORDER & SHADOW
                  GestureDetector(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        builder: (_) => SafeArea(
                          child: Wrap(
                            children: [
                              ListTile(
                                leading: Icon(Icons.camera_alt),
                                title: Text('Kamera'),
                                onTap: () {
                                  Navigator.pop(context);
                                  _pick(ImageSource.camera);
                                },
                              ),
                              ListTile(
                                leading: Icon(Icons.photo_library),
                                title: Text('Galeri'),
                                onTap: () {
                                  Navigator.pop(context);
                                  _pick(ImageSource.gallery);
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [primaryColor, primaryLightColor],
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 55,
                        backgroundColor: Colors.white,
                        backgroundImage:
                            _photoPath != null ? FileImage(File(_photoPath!)) : null,
                        child: _photoPath == null
                            ? Icon(Icons.camera_alt, size: 36, color: primaryColor)
                            : null,
                      ),
                    ),
                  ),

                  SizedBox(height: 20),

                  // TEXT FIELD
                  TextFormField(
                    controller: _usernameCtl,
                    decoration: InputDecoration(
                      labelText: 'Username',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      prefixIcon: Icon(Icons.person, color: primaryColor),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Username tidak boleh kosong' : null,
                  ),

                  SizedBox(height: 16),

                  TextFormField(
                    controller: _passwordCtl,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      labelText: 'Ganti Password (opsional)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      prefixIcon: Icon(Icons.lock, color: primaryColor),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure ? Icons.visibility_off : Icons.visibility,
                          color: primaryColor,
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    validator: (v) {
                      if (v != null && v.isNotEmpty && v.length < 4) {
                        return 'Password minimal 4 karakter';
                      }
                      return null;
                    },
                  ),

                  SizedBox(height: 25),

                  // BUTTON GRADIENT
                  Container(
                    width: double.infinity,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [primaryColor, primaryLightColor],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ElevatedButton(
                      onPressed: _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                      ),
                      child: Text(
                        'Simpan',
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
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