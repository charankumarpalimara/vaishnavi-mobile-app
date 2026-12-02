class SlotTimeItem {
  final String id;
  final String timeRange;
  final String period;
  final String? tag;
  final bool isAvailable;
  final int bookedCount;
  final int maxCapacity;
  final String? reason;

  const SlotTimeItem({
    required this.id,
    required this.timeRange,
    required this.period,
    this.tag,
    required this.isAvailable,
    this.bookedCount = 0,
    this.maxCapacity = 1,
    this.reason,
  });

  factory SlotTimeItem.fromJson(Map<String, dynamic> json) {
    return SlotTimeItem(
      id: json['id']?.toString() ?? '',
      timeRange: json['timeRange']?.toString() ?? '',
      period: json['period']?.toString() ?? 'Morning',
      tag: json['tag']?.toString(),
      isAvailable: json['isAvailable'] == true || json['isAvailable'] == 'true',
      bookedCount: (json['bookedCount'] as num?)?.toInt() ?? 0,
      maxCapacity: (json['maxCapacity'] as num?)?.toInt() ?? 1,
      reason: json['reason']?.toString(),
    );
  }
}

class DateAvailabilityItem {
  final String date;
  final String dayOfWeek;
  final bool isAvailable;
  final bool isBlocked;
  final String? blockReason;
  final bool isStoreOpen;
  final int totalSlots;
  final int availableSlotsCount;
  final int bookedSlotsCount;
  final List<SlotTimeItem> slots;

  const DateAvailabilityItem({
    required this.date,
    required this.dayOfWeek,
    required this.isAvailable,
    required this.isBlocked,
    this.blockReason,
    required this.isStoreOpen,
    required this.totalSlots,
    required this.availableSlotsCount,
    required this.bookedSlotsCount,
    required this.slots,
  });

  factory DateAvailabilityItem.fromJson(Map<String, dynamic> json) {
    final rawSlots = json['slots'] as List? ?? const [];
    return DateAvailabilityItem(
      date: json['date']?.toString() ?? '',
      dayOfWeek: json['dayOfWeek']?.toString() ?? '',
      isAvailable: json['isAvailable'] == true || json['isAvailable'] == 'true',
      isBlocked: json['isBlocked'] == true || json['isBlocked'] == 'true',
      blockReason: json['blockReason']?.toString(),
      isStoreOpen: json['isStoreOpen'] == null
          ? true
          : (json['isStoreOpen'] == true || json['isStoreOpen'] == 'true'),
      totalSlots: (json['totalSlots'] as num?)?.toInt() ?? 0,
      availableSlotsCount: (json['availableSlotsCount'] as num?)?.toInt() ?? 0,
      bookedSlotsCount: (json['bookedSlotsCount'] as num?)?.toInt() ?? 0,
      slots: rawSlots
          .map((e) => SlotTimeItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
