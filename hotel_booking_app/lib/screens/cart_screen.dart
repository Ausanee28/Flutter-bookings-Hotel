import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../api/api_service.dart';
import 'bookings_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _isBooking = false;

  Future<void> _selectDate(BuildContext context, CartProvider cart) async {
    final newDateRange = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: cart.checkInDate != null && cart.checkOutDate != null
          ? DateTimeRange(start: cart.checkInDate!, end: cart.checkOutDate!)
          : null,
    );

    if (newDateRange != null) {
      cart.setDates(newDateRange.start, newDateRange.end);
    }
  }

  Future<void> _submitBooking(CartProvider cart) async {
    if (cart.checkInDate == null || cart.checkOutDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select check-in and check-out dates.')));
      return;
    }
    
    setState(() => _isBooking = true);
    
    final apiService = ApiService();
    List<Map<String, dynamic>> roomsDetail = [];
    cart.items.forEach((key, item) {
      roomsDetail.add({
        'hotel_name': item.hotel.name,
        'room_type_id': item.roomType.id,
        'room_name': item.roomType.name,
        'quantity': item.quantity,
      });
    });

    Map<String, dynamic> bookingData = {
      'check_in_date': DateFormat('yyyy-MM-dd').format(cart.checkInDate!),
      'check_out_date': DateFormat('yyyy-MM-dd').format(cart.checkOutDate!),
      'total_price': cart.totalPrice.toStringAsFixed(2),
      'booking_details': {
        'summary': 'Multi-hotel booking',
        'rooms': roomsDetail,
      }
    };

    bool success = await apiService.createBooking(bookingData);
    
    if (mounted) {
      setState(() => _isBooking = false);
      if (success) {
        cart.clearCart();
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Booking Successful!'),
            content: const Text('Your booking has been confirmed.'),
            actions: [
              TextButton(
                child: const Text('OK'),
                onPressed: () {
                  Navigator.of(ctx).pop(); // Close dialog
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (ctx) => const BookingsScreen()),
                  );
                },
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Booking failed. Please try again.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Cart'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.calendar_today),
              label: Text(cart.checkInDate == null
                  ? 'Select Check-in & Check-out Dates'
                  : '${DateFormat.yMd().format(cart.checkInDate!)} - ${DateFormat.yMd().format(cart.checkOutDate!)}'),
              onPressed: () => _selectDate(context, cart),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50)
              ),
            ),
          ),
          Expanded(
            child: cart.items.isEmpty
                ? const Center(child: Text('Your cart is empty. Add some rooms!'))
                : ListView.builder(
                    itemCount: cart.items.length,
                    itemBuilder: (ctx, i) {
                      final cartItem = cart.items.values.toList()[i];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
                        child: ListTile(
                          leading: Image.network(cartItem.roomType.imageUrl, width: 50, fit: BoxFit.cover),
                          title: Text('${cartItem.roomType.name} - ${cartItem.hotel.name}'),
                          subtitle: Text('Price: \$${cartItem.roomType.price}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline),
                                onPressed: () => cart.removeSingleItem(cartItem.roomType.id),
                              ),
                              Text('${cartItem.quantity}', style: const TextStyle(fontSize: 16)),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline),
                                onPressed: () => cart.addItem(cartItem.hotel, cartItem.roomType),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: Text('Total: \$${cart.totalPrice.toStringAsFixed(2)}', style: Theme.of(context).textTheme.headlineSmall)),
              ElevatedButton(
                onPressed: (cart.items.isEmpty || cart.totalPrice <= 0 || _isBooking) ? null : () => _submitBooking(cart),
                child: _isBooking ? const CircularProgressIndicator(color: Colors.white) : const Text('Confirm Booking'),
              )
            ],
          ),
        ),
      ),
    );
  }
}