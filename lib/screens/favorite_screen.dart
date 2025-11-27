import 'package:flutter/material.dart';
import '../widgets/gradient_app_bar.dart';
import '../services/favorite_db_service.dart';
import '../models/favorite_model.dart';
import 'detail_screen.dart';
//import '../models/restaurant_model.dart';
import '../services/api_service.dart';

class FavoriteScreen extends StatefulWidget {
  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  List<FavoriteModel> favs = [];
  bool loading = true;
  final api = ApiService();

  @override
  void initState() {
    super.initState();
    _loadFavs();
  }

  Future<void> _loadFavs() async {
    setState(() => loading = true);
    final data = await FavoriteDbService.instance.getAll();
    setState(() {
      favs = data;
      loading = false;
    });
  }

  void _openDetailFromFav(FavoriteModel f) async {
    // fetch detail from API by id
    try {
      final r = await api.fetchRestaurantDetail(f.restaurantId);
      Navigator.push(context, MaterialPageRoute(builder: (_) => DetailScreen(restaurantId: f.restaurantId, restaurant: r)));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal memuat detail')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(title: Text('Favorit')),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : favs.isEmpty
              ? Center(child: Text('Belum ada favorit'))
              : ListView.builder(
                  itemCount: favs.length,
                  itemBuilder: (context, i) {
                    final f = favs[i];
                    return Card(
                      child: ListTile(
                        onTap: () => _openDetailFromFav(f),
                        leading: f.pictureId.isNotEmpty
                            ? Image.network('https://restaurant-api.dicoding.dev/images/small/${f.pictureId}', width: 64, fit: BoxFit.cover)
                            : SizedBox(width: 64, child: Icon(Icons.restaurant)),
                        title: Text(f.name),
                        subtitle: Text(f.city),
                        trailing: IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            await FavoriteDbService.instance.deleteByRestaurantId(f.restaurantId);
                            await _loadFavs();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Dihapus'),
                                backgroundColor: Colors.red,
                              ),
                            );

                          },
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}