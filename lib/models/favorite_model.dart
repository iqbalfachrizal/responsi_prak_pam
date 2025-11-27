class FavoriteModel {
  final int? id;
  final String restaurantId;
  final String name;
  final String city;
  final String pictureId;

  FavoriteModel({
    this.id,
    required this.restaurantId,
    required this.name,
    required this.city,
    required this.pictureId,
  });

  factory FavoriteModel.fromMap(Map<String, dynamic> m) => FavoriteModel(
        id: m['id'] as int?,
        restaurantId: m['restaurantId'] as String,
        name: m['name'] as String,
        city: m['city'] as String,
        pictureId: m['pictureId'] as String,
      );

  Map<String, dynamic> toMap() {
    return {
      'restaurantId': restaurantId,
      'name': name,
      'city': city,
      'pictureId': pictureId,
    };
  }
}