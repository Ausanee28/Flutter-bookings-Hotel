// lib/screens/hotel_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/hotel.dart';
import '../models/room_type.dart';
import '../api/api_service.dart';

class HotelDetailScreen extends StatefulWidget {
  final Hotel hotel;

  const HotelDetailScreen({super.key, required this.hotel});

  @override
  State<HotelDetailScreen> createState() => _HotelDetailScreenState();
}

class _HotelDetailScreenState extends State<HotelDetailScreen> {
  DateTime? _checkInDate;
  DateTime? _checkOutDate;
  double _totalPrice = 0.0;
  bool _isBooking = false;

  final ApiService apiService = ApiService();

  // REMOVED: No longer need to track individual room quantities.

  // initState is now empty as we don't need to initialize room quantities.
  @override
  void initState() {
    super.initState();
  }

  // CHANGED: Simplified price calculation logic.
  void _calculateTotalPrice() {
    double total = 0;
    // Ensure the hotel has at least one room type to prevent errors.
    if (_checkInDate != null &&
        _checkOutDate != null &&
        widget.hotel.roomTypes.isNotEmpty) {
      int nights = _checkOutDate!.difference(_checkInDate!).inDays;
      nights = nights > 0 ? nights : 0;

      // Assume booking one room of the first available type.
      RoomType defaultRoom = widget.hotel.roomTypes.first;
      total = double.parse(defaultRoom.price) * nights;
    }
    setState(() {
      _totalPrice = total;
    });
  }

  Future<void> _selectDate(BuildContext context, bool isCheckIn) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _checkInDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        if (isCheckIn) {
          _checkInDate = picked;
          if (_checkOutDate != null &&
              (_checkOutDate!.isBefore(_checkInDate!) ||
                  _checkOutDate!.isAtSameMomentAs(_checkInDate!))) {
            _checkOutDate = null;
          }
        } else {
          if (_checkInDate != null && picked.isAfter(_checkInDate!)) {
            _checkOutDate = picked;
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('Check-out date must be after check-in date.')),
            );
          }
        }
        _calculateTotalPrice();
      });
    }
  }

  // CHANGED: Simplified booking submission logic.
  void _submitBooking() async {
    // Validation
    if (_checkInDate == null || _checkOutDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please select check-in and check-out dates.')));
      return;
    }
    // Ensure there's a room to book
    if (widget.hotel.roomTypes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('This hotel has no rooms available.')));
      return;
    }

    setState(() => _isBooking = true);

    // Assume booking one room of the first type
    RoomType defaultRoom = widget.hotel.roomTypes.first;

    Map<String, dynamic> bookingData = {
      'check_in_date': DateFormat('yyyy-MM-dd').format(_checkInDate!),
      'check_out_date': DateFormat('yyyy-MM-dd').format(_checkOutDate!),
      'total_price': _totalPrice.toStringAsFixed(2),
      'booking_details': {
        'hotel_id': widget.hotel.id,
        'hotel_name': widget.hotel.name,
        'rooms': [
          {
            'room_type_id': defaultRoom.id,
            'room_name': defaultRoom.name,
            'quantity': 1 // Hardcode quantity to 1
          }
        ],
      }
    };

    bool success = await apiService.createBooking(bookingData);

    setState(() => _isBooking = false);

    if (success && mounted) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Booking Successful!'),
          content: const Text('Your booking has been confirmed.'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop(); // Close dialog
                Navigator.of(context).pop(); // Go back to Home
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Booking failed. Please try again.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.hotel.name),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date Selection
            Text('Select Dates',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _selectDate(context, true),
                  icon: const Icon(Icons.calendar_today),
                  label: Text(_checkInDate == null
                      ? 'Check-in'
                      : DateFormat.yMd().format(_checkInDate!)),
                ),
                ElevatedButton.icon(
                  onPressed: _checkInDate == null ? null : () => _selectDate(context, false),
                  icon: const Icon(Icons.calendar_today),
                  label: Text(_checkOutDate == null
                      ? 'Check-out'
                      : DateFormat.yMd().format(_checkOutDate!)),
                ),
              ],
            ),
            
            // REMOVED: The entire "Select Rooms" ListView.builder is gone.
          ],
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total: \$${_totalPrice.toStringAsFixed(2)}',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              ElevatedButton(
                onPressed: (_totalPrice > 0 && !_isBooking)
                    ? _submitBooking
                    : null,
                child: _isBooking
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white))
                    : const Text('Book Now'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}