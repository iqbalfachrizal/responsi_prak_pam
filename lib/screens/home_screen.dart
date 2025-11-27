import 'package:flutter/material.dart';
import '../widgets/gradient_app_bar.dart';
import '../services/api_service.dart';
import '../models/restaurant_model.dart';
//import 'detail_screen.dart';
//import 'favorite_screen.dart';
//import 'edit_profile_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/shared_prefs_util.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../services/favorite_db_service.dart';
import '../models/favorite_model.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService api = ApiService();
  List<Restaurant> list = [];
  List<Restaurant> _fullList = []; // Daftar lengkap yang tidak difilter
  bool loading = true;
  String username = '';
  String? photoPath;
  final picker = ImagePicker();
  final TextEditingController _searchController = TextEditingController(); // Menggunakan Controller

  // Warna primer yang konsisten
  static const Color primaryColor = Color(0xFF1E88E5); 

  // State dan Daftar untuk filter kategori
  String _selectedCategory = 'Semua'; 
  final List<String> _categories = [
    'Semua', 'Italia', 'Modern', 'Sunda', 'Jawa', 'Bali'
  ];

  @override
  void initState() {
    super.initState();
    _load();
    Future.delayed(Duration(milliseconds: 150), () {
      if (mounted) _loadUser();
    });
  }
  
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // FUNGSI INI HANYA UNTUK MEMUAT LIST LENGKAP SAAT APLIKASI PERTAMA KALI DIBUKA
  Future<void> _load() async {
    setState(() => loading = true);
    try {
      final data = await api.fetchRestaurantList();
      setState(() {
        _fullList = data; // Simpan data lengkap di sini
        list = data;      // Tampilkan data lengkap di list
      });
      // Reset filter dan search bar saat load penuh
      _selectedCategory = 'Semua';
      _searchController.clear();
    } catch (e) {
      setState(() {
        _fullList = [];
        list = [];
      });
    } finally {
      setState(() => loading = false);
    }
  }

  // FUNGSI UTAMA YANG MENGURUS SEMUA PENCARIAN & FILTER
  Future<void> _performSearchAndFilter(String query, String category) async {
    String finalQuery = query.trim();
    bool resetToFullList = false;

    // 1. Tentukan query API
    if (category == 'Semua' && finalQuery.isEmpty) {
        // Kasus A: Jika filter = Semua DAN search bar kosong -> Reset
        resetToFullList = true;
    } else if (category != 'Semua') {
        // Kasus B: Jika filter aktif (e.g., Italia)
        // Gabungkan kategori ke dalam query agar API search bisa mencocokkan kategori.
        finalQuery = (finalQuery.isEmpty ? category : '$finalQuery $category').trim();
    }
    
    // 2. Terapkan hasil
    if (resetToFullList) {
        // Kasus A: Reset
        setState(() {
            list = _fullList;
            loading = false;
        });
        return;
    }

    // Kasus B, C: Panggil API Search (baik itu untuk teks search ATAU filter kategori)
    setState(() => loading = true);
    try {
      final results = await api.search(finalQuery);
      setState(() {
        list = results;
      });
    } catch (e) {
      setState(() {
        list = [];
      });
    } finally {
      setState(() => loading = false);
    }
  }


  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      username = prefs.getString(SharedPrefsUtil.kUsername) ?? '';
      photoPath = prefs.getString(SharedPrefsUtil.kPhotoPath);
    });
  }

  // ignore: unused_element
  Future<void> _pickPhoto(ImageSource source) async {
    final picked =
        await picker.pickImage(source: source, maxWidth: 800, maxHeight: 800);
    if (picked != null) {
      final file = File(picked.path);
      final docs = await getApplicationDocumentsDirectory();
      final fileName = p.basename(picked.path);
      final saved = await file.copy('${docs.path}/$fileName');

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(SharedPrefsUtil.kPhotoPath, saved.path);

      setState(() => photoPath = saved.path);
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(SharedPrefsUtil.kIsLogged, false);

    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  Future<void> _confirmLogout() async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Konfirmasi Logout'),
          content: Text('Yakin mau logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Batal', style: TextStyle(color: primaryColor)),
            ),
            ElevatedButton(
              // Menggunakan style yang seragam dengan tombol Login
              style: ElevatedButton.styleFrom(backgroundColor: primaryColor, foregroundColor: Colors.white),
              onPressed: () async {
                Navigator.pop(context);
                await _logout();
              },
              child: Text('Ya'),
            ),
          ],
        );
      },
    );
  }

  void _openEdit() async {
    await Navigator.pushNamed(context, '/edit_profile');
    _loadUser(); // refresh nama & foto
  }

  void _openFavorites() async {
    Navigator.pushNamed(context, '/favorites');
  }

  void _openDetail(Restaurant r) {
    Navigator.pushNamed(context, '/detail', arguments: {
      'id': r.id,
      'restaurant': r,
    });
  }

  // Widget BARU untuk menampilkan tombol filter kategori
  Widget _buildCategoryFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: _categories.map((category) {
          final isSelected = category == _selectedCategory;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(category),
              selected: isSelected,
              // Warna seragam biru
              selectedColor: primaryColor,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal
              ),
              backgroundColor: Colors.grey.shade200,
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _selectedCategory = category;
                    // Panggil fungsi utama dengan kategori baru dan query saat ini
                    _performSearchAndFilter(_searchController.text, category); 
                  });
                }
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  // PERUBAHAN UTAMA: Membuat item list 3 baris dengan desain elegan
  Widget _buildItem(Restaurant r) {
    return InkWell( // Mengganti Card/ListTile dengan InkWell untuk kontrol visual lebih baik
      onTap: () => _openDetail(r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.15), // Shadow lebih tipis
              spreadRadius: 1,
              blurRadius: 5,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar Restoran
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: r.pictureId.isNotEmpty
                  ? Image.network(
                      'https://restaurant-api.dicoding.dev/images/medium/${r.pictureId}',
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      width: 80,
                      height: 80,
                      color: Colors.grey.shade200,
                      child: Icon(Icons.restaurant, color: Colors.grey),
                    ),
            ),
            SizedBox(width: 12),
            
            // Detail (Nama, Lokasi, Rating)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // BARIS 1: Nama Restoran (Bold)
                  Text(
                    r.name,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4),

                  // BARIS 2: Lokasi
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 16, color: primaryColor),
                      SizedBox(width: 4),
                      Text(
                        r.city,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4),

                  // BARIS 3: Rating
                  Row(
                    children: [
                      Icon(Icons.star, size: 16, color: Colors.amber),
                      SizedBox(width: 4),
                      Text(
                        r.rating.toString(),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Ikon Favorit
            FutureBuilder<bool>(
              future: FavoriteDbService.instance.exists(r.id),
              builder: (context, snap) {
                final isFav = snap.data ?? false;
                return IconButton(
                  icon:
                      Icon(Icons.favorite, color: isFav ? Colors.red : Colors.grey.shade300),
                  onPressed: () async {
                    if (isFav) {
                      await FavoriteDbService.instance.deleteByRestaurantId(r.id);
                    } else {
                      await FavoriteDbService.instance.insert(
                        FavoriteModel(
                          restaurantId: r.id,
                          name: r.name,
                          city: r.city,
                          pictureId: r.pictureId,
                        ),
                      );
                    }

                    setState(() {});

                    final snack = SnackBar(
                      content: Text(
                          isFav ? 'Dihapus dari favorit' : 'Ditambahkan ke favorit'),
                      backgroundColor: isFav ? Colors.red : Color(0xFF43A047),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(snack);
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: Row(
          children: [
            CircleAvatar(
              backgroundImage:
                  photoPath != null ? FileImage(File(photoPath!)) : null,
              child: photoPath == null ? Icon(Icons.person) : null,
              backgroundColor: Colors.white, // Menghilangkan warna background alay
            ),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Hallo, ${username.isNotEmpty ? username : 'Guest'}',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),

          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.edit),
            onPressed: _openEdit,
            tooltip: 'Edit Profil',
          ),
          IconButton(
            icon: Icon(Icons.favorite),
            onPressed: _openFavorites,
            tooltip: 'Favorit',
          ),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: _confirmLogout,
            tooltip: 'Logout',
          ),
        ],
      ),

      body: Column(
        children: [
          // 1. Search Bar (Disesuaikan dengan tema elegan)
          Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari kategori atau nama restoran (contoh: modern)',
                prefixIcon: Icon(Icons.search, color: primaryColor),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: primaryColor, width: 2)),
                contentPadding: EdgeInsets.symmetric(vertical: 0, horizontal: 10)
              ),
              onSubmitted: (v) => _performSearchAndFilter(v, _selectedCategory),
            ),
          ),
          
          // 2. Filter Kategori (BARU)
          _buildCategoryFilters(),
          SizedBox(height: 8),

          // 3. List Restoran
          Expanded(
            child: loading
                ? Center(child: CircularProgressIndicator(color: primaryColor))
                : list.isEmpty && (_searchController.text.isNotEmpty || _selectedCategory != 'Semua') 
                  ? Center(child: Text('Tidak ada hasil yang sesuai dengan filter/pencarian ini'))
                  : list.isEmpty
                    ? Center(child: Text('Tidak ada restoran yang tersedia. Tarik ke bawah untuk refresh.'))
                    : RefreshIndicator(
                        onRefresh: _load,
                        color: primaryColor,
                        child: ListView.builder(
                          itemCount: list.length,
                          itemBuilder: (context, i) => _buildItem(list[i]),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}