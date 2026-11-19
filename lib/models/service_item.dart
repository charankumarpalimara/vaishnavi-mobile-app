class ServiceItem {
  final String id;
  final String title;
  final String categoryId;
  final String categoryName;
  final int price;
  final int? originalPrice;
  final int durationMinutes;
  final double rating;
  final int reviewsCount;
  final String description;
  final List<String> inclusions;
  final String? badge;
  final String? imageUrl;

  const ServiceItem({
    required this.id,
    required this.title,
    required this.categoryId,
    required this.categoryName,
    required this.price,
    this.originalPrice,
    required this.durationMinutes,
    required this.rating,
    required this.reviewsCount,
    required this.description,
    required this.inclusions,
    this.badge,
    this.imageUrl,
  });

  int get discountPercentage {
    if (originalPrice == null || originalPrice! <= price) return 0;
    return (((originalPrice! - price) / originalPrice!) * 100).round();
  }
}

