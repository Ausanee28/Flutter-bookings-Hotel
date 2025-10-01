class Booking {
  final int id;
  final String checkInDate;
  final String checkOutDate;
  final String totalPrice;
  final Map<String, dynamic> bookingDetails;

  Booking({
    required this.id,
    required this.checkInDate,
    required this.checkOutDate,
    required this.totalPrice,
    required this.bookingDetails,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'],
      checkInDate: json['check_in_date'],
      checkOutDate: json['check_out_date'],
      totalPrice: json['total_price'],
      bookingDetails: json['booking_details'] as Map<String, dynamic>,
    );
  }

  String get bookingSummary {
     return bookingDetails['summary'] ?? bookingDetails['hotel_name'] ?? 'Booking Details';
  }
}