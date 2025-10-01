import 'room_type.dart';

class Hotel {
  final int id;
  final String name;
  final String address;
  final String imageUrl;
  final List<RoomType> roomTypes;

  Hotel({
    required this.id,
    required this.name,
    required this.address,
    required this.imageUrl,
    required this.roomTypes,
  });

  factory Hotel.fromJson(Map<String, dynamic> json) {
    final roomListFromJson = json['room_types'] as List? ?? [];
    final List<RoomType> rooms = roomListFromJson
        .map((roomJson) => RoomType.fromJson(roomJson as Map<String, dynamic>))
        .toList();

    return Hotel(
      id: json['id'],
      name: json['name'],
      address: json['address'],
      imageUrl: json['image_url'],
      roomTypes: rooms,
    );
  }
}