class RoomType {
  final int id;
  final String name;
  final String price;
  final String imageUrl;

  RoomType(
      {required this.id,
      required this.name,
      required this.price,
      required this.imageUrl});

  factory RoomType.fromJson(Map<String, dynamic> json) {
    return RoomType(
      id: json['id'],
      name: json['name'],
      price: json['price'],
      imageUrl: json['image_url'],
    );
  }
}