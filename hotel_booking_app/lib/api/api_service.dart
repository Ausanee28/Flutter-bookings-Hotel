// lib/api/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/hotel.dart';
import '../models/booking.dart';

class ApiService {
  // !! สำคัญ: ถ้าใช้ Android Emulator ให้ใช้ 10.0.2.2 แต่ถ้าใช้ iOS Simulator/Web ให้ใช้ localhost หรือ 127.0.0.1
  static const String _baseUrl = 'http://127.0.0.1:8000/api/';

  // GET: ดึงรายการโรงแรมทั้งหมด
  Future<List<Hotel>> fetchHotels() async {
    final response = await http.get(Uri.parse('${_baseUrl}hotels/'));

    if (response.statusCode == 200) {
      List jsonResponse = json.decode(utf8.decode(response.bodyBytes));
      return jsonResponse.map((hotel) => Hotel.fromJson(hotel)).toList();
    } else {
      throw Exception('Failed to load hotels');
    }
  }

  // POST: สร้างการจอง
  Future<bool> createBooking(Map<String, dynamic> bookingData) async {
    final response = await http.post(
      Uri.parse('${_baseUrl}bookings/'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(bookingData),
    );

    if (response.statusCode == 201) { // 201 Created
      return true;
    } else {
      print('Failed to create booking: ${response.body}');
      return false;
    }
  }

   Future<List<Booking>> fetchBookings() async {
    final response = await http.get(Uri.parse('${_baseUrl}bookings/'));

    if (response.statusCode == 200) {
      List jsonResponse = json.decode(utf8.decode(response.bodyBytes));
      return jsonResponse.map((booking) => Booking.fromJson(booking)).toList();
    } else {
      throw Exception('Failed to load bookings');
    }
  }
}