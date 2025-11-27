// lib/models/restaurant_model.dart

class Restaurant {
  final String id;
  final String name;
  final String description;
  final String pictureId;
  final String city;
  final double rating;
  final String address;
  final List<String> categories;
  final Map<String, List<String>> menus; // foods, drinks
  
  // PERUBAHAN: Hapus 'final' agar properti ini bisa diubah (di-set)
  // PERUBAHAN: Ganti tipe data menjadi List<Map<String, String?>> 
  //             untuk konsistensi dengan ApiService setelah postReview.
  List<Map<String, String?>> customerReviews;

  Restaurant({
    required this.id,
    required this.name,
    required this.description,
    required this.pictureId,
    required this.city,
    required this.rating,
    required this.address,
    required this.categories,
    required this.menus,
    required this.customerReviews,
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    // rating might be int or double -> ensure double conversion
    double parsedRating;
    final rawRating = json['rating'];
    if (rawRating is int) {
      parsedRating = rawRating.toDouble();
    } else if (rawRating is double) {
      parsedRating = rawRating;
    } else if (rawRating is String) {
      parsedRating = double.tryParse(rawRating) ?? 0.0;
    } else {
      parsedRating = 0.0;
    }

    List<String> categories = [];
    if (json['categories'] is List) {
      categories = List<Map<String, dynamic>>.from(json['categories']).map((e) => e['name'] as String).toList();
    }

    Map<String, List<String>> menus = {'foods': [], 'drinks': []};
    if (json['menus'] != null) {
      final m = json['menus'];
      if (m['foods'] is List) {
        menus['foods'] = List<Map<String, dynamic>>.from(m['foods']).map((e) => e['name'] as String).toList();
      }
      if (m['drinks'] is List) {
        menus['drinks'] = List<Map<String, dynamic>>.from(m['drinks']).map((e) => e['name'] as String).toList();
      }
    }

    // PERUBAHAN: Menggunakan tipe List<Map<String, String?>> untuk reviews
    List<Map<String, String?>> reviews = [];
    if (json['customerReviews'] is List) {
      reviews = List<Map<String, dynamic>>.from(json['customerReviews'])
          // Ubah pemetaan agar sesuai dengan tipe List<Map<String, String?>>
          .map((e) => {'name': e['name'] as String?, 'review': e['review'] as String?, 'date': e['date'] as String?})
          .toList();
    }

    return Restaurant(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      pictureId: json['pictureId'] ?? '',
      city: json['city'] ?? '',
      rating: parsedRating,
      address: json['address'] ?? '',
      categories: categories,
      menus: menus,
      customerReviews: reviews,
    );
  }
}