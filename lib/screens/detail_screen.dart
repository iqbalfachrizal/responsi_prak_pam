import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/restaurant_model.dart';
import '../widgets/gradient_app_bar.dart';
import '../services/favorite_db_service.dart';
import '../models/favorite_model.dart';

class DetailScreen extends StatefulWidget {
  final String restaurantId;
  final Restaurant? restaurant;
  DetailScreen({required this.restaurantId, this.restaurant});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final ApiService api = ApiService();
  Restaurant? resto;
  bool loading = true;
  bool isFav = false;

  // Controller untuk input review
  final TextEditingController _nameController = TextEditingController(text: 'Pengguna Baru'); 
  final TextEditingController _reviewController = TextEditingController();

  // Warna primer yang konsisten
  static const Color primaryColor = Color(0xFF1E88E5); 

  // --- START: LOGIC (TIDAK DIUBAH) ---

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    try {
      final r = await api.fetchRestaurantDetail(widget.restaurantId);
      final fav = await FavoriteDbService.instance.exists(r.id);
      setState(() {
        resto = r;
        isFav = fav;
      });
    } catch (e) {
      // print('Error load detail: $e');
    } finally {
      setState(() => loading = false);
    }
  }

  void _toggleFavorite() async {
    if (resto == null) return;
    if (isFav) {
      await FavoriteDbService.instance.deleteByRestaurantId(resto!.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Dihapus dari favorit'), backgroundColor: Colors.red),
      );
    } else {
      await FavoriteDbService.instance.insert(FavoriteModel(
        restaurantId: resto!.id,
        name: resto!.name,
        city: resto!.city,
        pictureId: resto!.pictureId,
      ));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ditambahkan ke favorit'), backgroundColor: Color(0xFF43A047)),
      );
    }
    setState(() => isFav = !isFav);
  }

  // Fungsi untuk menampilkan dialog input review
  void _showReviewDialog() {
    if (resto == null) return;
    _reviewController.clear(); 
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: Text('Tambahkan Review Anda', style: TextStyle(fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Nama Anda',
                    hintText: 'Masukkan nama Anda',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: primaryColor, width: 2),
                    ),
                  ),
                ),
                SizedBox(height: 15),
                TextField(
                  controller: _reviewController,
                  decoration: InputDecoration(
                    labelText: 'Tulis Review Anda',
                    hintText: 'Bagaimana pengalaman Anda?',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: primaryColor, width: 2),
                    ),
                  ),
                  maxLines: 3,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Batal', style: TextStyle(color: Colors.grey.shade700)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor, 
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                Navigator.pop(context); 
                _submitReview(); 
              },
              child: Text('Kirim Review'),
            ),
          ],
        );
      },
    );
  }

  // Fungsi untuk mengirim review ke API
  void _submitReview() async {
    if (resto == null) return;
    final name = _nameController.text.trim();
    final review = _reviewController.text.trim();

    if (name.isEmpty || review.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Nama dan Review tidak boleh kosong!'), 
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => loading = true);
    try {
      final newReviews = await api.postReview(resto!.id, name, review);
      setState(() {
        resto!.customerReviews = newReviews; // Perbarui list review di state
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Review berhasil ditambahkan!'), backgroundColor: primaryColor),
        );
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menambahkan review: ${e.toString()}'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  // --- END: LOGIC (TIDAK DIUBAH) ---

  // --- START: UI HELPER (MODIFIED for Grid View) ---

  // Widget untuk menampilkan bagian judul/sub-judul dengan styling
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  // Widget untuk menampilkan daftar menu
  Widget _buildMenuList(String title, List<String>? items) {
    if (items == null || items.isEmpty) {
      return SizedBox.shrink(); // Tidak tampilkan jika kosong
    }
    
    // Perhitungan tinggi GridView agar dapat ditampilkan di SingleChildScrollView
    final itemHeight = 40.0;
    final spacing = 10.0;
    final crossAxisCount = 2;
    final rowCount = (items.length / crossAxisCount).ceil();
    final totalHeight = (rowCount * itemHeight) + ((rowCount - 1) * spacing);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
          child: Text(
            title,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey.shade800),
          ),
        ),
        SizedBox(height: 8),
        Container(
          margin: EdgeInsets.symmetric(horizontal: 16),
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          // MODIFIKASI: Menggunakan GridView untuk tata letak rata kiri kanan
          child: (items.isEmpty)
              ? Center(child: Text('Tidak ada item menu', style: TextStyle(color: Colors.grey)))
              : SizedBox(
                  height: totalHeight, // Mengatur tinggi agar tidak terjadi error unbounded
                  child: GridView.builder(
                    padding: EdgeInsets.zero,
                    physics: NeverScrollableScrollPhysics(), // Menonaktifkan scroll GridView
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount, // 2 kolom
                      crossAxisSpacing: spacing,
                      mainAxisSpacing: spacing,
                      childAspectRatio: 5, // Mengatur rasio agar item tidak terlalu panjang
                    ),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return Container(
                        alignment: Alignment.centerLeft, // Rata kiri di dalam kotak
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: primaryColor.withOpacity(0.3)),
                        ),
                        child: Text(
                          item,
                          style: TextStyle(color: primaryColor, fontSize: 13, fontWeight: FontWeight.w500),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    },
                  ),
                ),
        ),
        SizedBox(height: 16),
      ],
    );
  }
  
  // --- END: UI HELPER ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: Text('Detail Restoran', style: TextStyle(color: Colors.white)), // Text title AppBar
        actions: [
          IconButton(
            icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
            color: isFav ? Colors.redAccent : Colors.white, // Warna ikon favorit
            onPressed: _toggleFavorite,
          )
        ],
      ),
      body: loading
          ? Center(child: CircularProgressIndicator(color: primaryColor))
          : resto == null
              ? Center(child: Text('Tidak dapat memuat data restoran.', style: TextStyle(color: Colors.grey.shade700)))
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Gambar Restoran
                      if (resto!.pictureId.isNotEmpty)
                        Hero( // Hero animation untuk gambar utama
                          tag: 'restaurantImage-${resto!.id}',
                          child: Image.network(
                            'https://restaurant-api.dicoding.dev/images/large/${resto!.pictureId}',
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: 250,
                            errorBuilder: (context, error, stackTrace) => Container(
                              height: 250,
                              color: Colors.grey.shade200,
                              child: Center(child: Icon(Icons.broken_image, size: 50, color: Colors.grey)),
                            ),
                          ),
                        ),
                      
                      // Informasi Dasar Restoran
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              resto!.name,
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(Icons.location_on, size: 18, color: primaryColor),
                                SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    '${resto!.address}, ${resto!.city}',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey.shade700,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(Icons.star, size: 18, color: Colors.amber),
                                SizedBox(width: 6),
                                Text(
                                  '${resto!.rating}',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 16),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: resto!.categories.map((c) => Chip(
                                label: Text(c, style: TextStyle(color: primaryColor)),
                                backgroundColor: primaryColor.withOpacity(0.1),
                                side: BorderSide(color: primaryColor.withOpacity(0.3)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              )).toList(),
                            ),
                          ],
                        ),
                      ),
                      
                      Divider(height: 1, indent: 16, endIndent: 16, color: Colors.grey.shade300),
                      SizedBox(height: 16),

                      // Deskripsi Restoran
                      _buildSectionTitle('Deskripsi'),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.1), 
                                spreadRadius: 1,
                                blurRadius: 3,
                                offset: Offset(0, 1),
                              ),
                            ],
                          ),
                          child: Text(
                            resto!.description,
                            textAlign: TextAlign.justify,
                            style: TextStyle(fontSize: 15, height: 1.5, color: Colors.grey.shade800),
                          ),
                        ),
                      ),
                      SizedBox(height: 24),

                      // Menu Makanan (Sudah diubah ke GridView)
                      _buildSectionTitle('Menu Makanan'),
                      _buildMenuList('Makanan', resto!.menus['foods']),
                      
                      // Menu Minuman (Sudah diubah ke GridView)
                      _buildSectionTitle('Menu Minuman'),
                      _buildMenuList('Minuman', resto!.menus['drinks']),
                      
                      SizedBox(height: 16),
                      Divider(height: 1, indent: 16, endIndent: 16, color: Colors.grey.shade300),
                      SizedBox(height: 16),

                      // Customer Reviews
                      _buildSectionTitle('Ulasan Pelanggan'),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            icon: Icon(Icons.rate_review, color: primaryColor),
                            label: Text(
                              'Tambahkan Ulasan', 
                              style: TextStyle(color: primaryColor, fontWeight: FontWeight.w600)
                            ),
                            onPressed: _showReviewDialog,
                            style: TextButton.styleFrom(
                              backgroundColor: primaryColor.withOpacity(0.05),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)
                            ),
                          ),
                        ),
                      ),
                      
                      SizedBox(height: 10),
                      if (resto!.customerReviews.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Text(
                            'Belum ada ulasan. Jadilah yang pertama!',
                            style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey.shade600),
                          ),
                        )
                      else
                        ...resto!.customerReviews.map((r) => Card(
                              margin: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                              elevation: 2,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          r['name'] ?? 'Anonim',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                            color: Colors.black87,
                                          ),
                                        ),
                                        Text(
                                          r['date'] ?? '',
                                          style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      r['review'] ?? '',
                                      style: TextStyle(fontSize: 15, color: Colors.grey.shade800),
                                      textAlign: TextAlign.justify,
                                    ),
                                  ],
                                ),
                              ),
                            )).toList(),
                      SizedBox(height: 24), // Tambahan padding di bagian bawah
                    ],
                  ),
                ),
    );
  }
}