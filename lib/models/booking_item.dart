class BookingServiceLine {
  final String title;
  final int price;
  final int quantity;
  final String? imageUrl;

  const BookingServiceLine({
    required this.title,
    required this.price,
    this.quantity = 1,
    this.imageUrl,
  });

  int get subtotal => price * quantity;
}

enum BookingStatus {
  pending,
  confirmed,
  completed,
  cancelled,
}

enum ServiceDeliveryType {
  homeVisit,
  studioVisit,
}

class BookingItem {
  final String id;
  final String clientName;
  final String phone;
  final ServiceDeliveryType serviceType;
  final String address;
  final String date;
  final String timeSlot;
  final List<BookingServiceLine> services;
  final int totalAmount;
  final BookingStatus status;
  final String? notes;
  final String createdAt;

  const BookingItem({
    required this.id,
    required this.clientName,
    required this.phone,
    required this.serviceType,
    required this.address,
    required this.date,
    required this.timeSlot,
    required this.services,
    required this.totalAmount,
    required this.status,
    this.notes,
    required this.createdAt,
  });

  String get statusLabel {
    switch (status) {
      case BookingStatus.pending:
        return 'Pending';
      case BookingStatus.confirmed:
        return 'Confirmed';
      case BookingStatus.completed:
        return 'Completed';
      case BookingStatus.cancelled:
        return 'Cancelled';
    }
  }

  String get serviceTypeLabel {
    return serviceType == ServiceDeliveryType.homeVisit
        ? 'Doorstep Home Visit'
        : 'Visiting Bahadurpally Studio';
  }
}

