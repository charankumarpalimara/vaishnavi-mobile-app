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

  factory BookingServiceLine.fromJson(Map<String, dynamic> json) {
    return BookingServiceLine(
      title: json['title']?.toString() ?? '',
      price: (json['price'] as num?)?.toInt() ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      imageUrl: json['imageUrl']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'price': price,
    'quantity': quantity,
    'imageUrl': imageUrl,
  };
}

enum BookingStatus { pending, confirmed, completed, cancelled }

enum ServiceDeliveryType { homeVisit, studioVisit }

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

  BookingItem copyWith({
    String? id,
    String? clientName,
    String? phone,
    ServiceDeliveryType? serviceType,
    String? address,
    String? date,
    String? timeSlot,
    List<BookingServiceLine>? services,
    int? totalAmount,
    BookingStatus? status,
    String? notes,
    String? createdAt,
  }) {
    return BookingItem(
      id: id ?? this.id,
      clientName: clientName ?? this.clientName,
      phone: phone ?? this.phone,
      serviceType: serviceType ?? this.serviceType,
      address: address ?? this.address,
      date: date ?? this.date,
      timeSlot: timeSlot ?? this.timeSlot,
      services: services ?? this.services,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory BookingItem.fromJson(Map<String, dynamic> json) {
    return BookingItem(
      id: json['id']?.toString() ?? '',
      clientName: json['clientName']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      serviceType: json['serviceType'] == 'studio'
          ? ServiceDeliveryType.studioVisit
          : ServiceDeliveryType.homeVisit,
      address: json['address']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      timeSlot: json['timeSlot']?.toString() ?? '',
      services:
          (json['services'] as List?)
              ?.map(
                (s) => BookingServiceLine.fromJson(s as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      totalAmount: (json['totalAmount'] as num?)?.toInt() ?? 0,
      status: _parseBookingStatus(json['status']?.toString()),
      notes: json['notes']?.toString(),
      createdAt:
          json['createdAt']?.toString() ?? DateTime.now().toIso8601String(),
    );
  }

  static BookingStatus _parseBookingStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'confirmed':
        return BookingStatus.confirmed;
      case 'completed':
        return BookingStatus.completed;
      case 'cancelled':
        return BookingStatus.cancelled;
      default:
        return BookingStatus.pending;
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'clientName': clientName,
    'phone': phone,
    'serviceType': serviceType == ServiceDeliveryType.studioVisit
        ? 'studio'
        : 'home',
    'address': address,
    'date': date,
    'timeSlot': timeSlot,
    'services': services.map((s) => s.toJson()).toList(),
    'totalAmount': totalAmount,
    'status': statusLabel,
    'notes': notes,
    'createdAt': createdAt,
  };
}
