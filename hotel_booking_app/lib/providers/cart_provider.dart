import 'package:flutter/material.dart';
import '../models/hotel.dart';
import '../models/room_type.dart';

class CartItem {
  final Hotel hotel;
  final RoomType roomType;
  int quantity;

  CartItem({required this.hotel, required this.roomType, this.quantity = 1});
}

class CartProvider with ChangeNotifier {
  final Map<int, CartItem> _items = {};
  DateTime? checkInDate;
  DateTime? checkOutDate;

  Map<int, CartItem> get items => {..._items};

  int get totalItems {
    return _items.values.fold(0, (sum, item) => sum + item.quantity);
  }

  double get totalPrice {
    double total = 0.0;
    if (checkInDate == null || checkOutDate == null) {
      return total;
    }
    int nights = checkOutDate!.difference(checkInDate!).inDays;
    if (nights <= 0) nights = 0;

    _items.forEach((key, cartItem) {
      total += double.parse(cartItem.roomType.price) * cartItem.quantity * nights;
    });
    return total;
  }
  
  void setDates(DateTime? checkIn, DateTime? checkOut) {
    checkInDate = checkIn;
    checkOutDate = checkOut;
    notifyListeners();
  }

  void addItem(Hotel hotel, RoomType roomType) {
    if (_items.containsKey(roomType.id)) {
      _items.update(
          roomType.id,
          (existing) => CartItem(
              hotel: existing.hotel,
              roomType: existing.roomType,
              quantity: existing.quantity + 1));
    } else {
      _items.putIfAbsent(
          roomType.id, () => CartItem(hotel: hotel, roomType: roomType));
    }
    notifyListeners();
  }

  void removeSingleItem(int roomTypeId) {
    if (!_items.containsKey(roomTypeId)) return;
    if (_items[roomTypeId]!.quantity > 1) {
      _items.update(
          roomTypeId,
          (existing) => CartItem(
              hotel: existing.hotel,
              roomType: existing.roomType,
              quantity: existing.quantity - 1));
    } else {
      _items.remove(roomTypeId);
    }
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    checkInDate = null;
    checkOutDate = null;
    notifyListeners();
  }
}