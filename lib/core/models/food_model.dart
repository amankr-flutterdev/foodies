class FoodModel {
  final int id;
  final String name;
  final int price;
  final String image;
  final String description;
  final double rating;

  FoodModel({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    required this.description,
    required this.rating,
  });

  factory FoodModel.fromJson(Map<String, dynamic> j) => FoodModel(
    id: int.parse('${j['id']}'),
    name: '${j['name']}',
    price: (double.tryParse('${j['price']}') ?? 0).round(),
    image: '${j['image_url'] ?? ''}',
    description: '${j['description'] ?? ''}',
    rating: double.tryParse('${j['rating']}') ?? 0,
  );
}
