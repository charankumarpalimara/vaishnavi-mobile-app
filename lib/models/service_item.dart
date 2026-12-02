class ServiceItem {
  final String id;
  final String? mongoId;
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
  final String? image;

  const ServiceItem({
    required this.id,
    this.mongoId,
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
    this.image,
  });

  String get apiId =>
      (mongoId != null && mongoId!.isNotEmpty) ? mongoId! : id;

  int get discountPercentage {
    if (originalPrice == null || originalPrice! <= price) return 0;
    return (((originalPrice! - price) / originalPrice!) * 100).round();
  }

  factory ServiceItem.fromJson(Map<String, dynamic> json) {
    final rawImage = json['image']?.toString() ?? json['imageUrl']?.toString();
    final rawBadge = json['badge']?.toString() ?? json['tag']?.toString();
    return ServiceItem(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      mongoId: json['_id']?.toString(),
      title: json['title']?.toString() ?? json['name']?.toString() ?? '',
      categoryId: json['categoryId']?.toString() ?? '',
      categoryName: json['categoryName']?.toString() ?? '',
      price: (json['price'] as num?)?.toInt() ?? 0,
      originalPrice: (json['originalPrice'] as num?)?.toInt(),
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 30,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.9,
      reviewsCount: (json['reviewsCount'] as num?)?.toInt() ?? 12,
      description: json['description']?.toString() ?? '',
      inclusions:
          (json['inclusions'] as List?)?.map((e) => e.toString()).toList() ??
          const [],
      badge: rawBadge,
      imageUrl: rawImage,
      image: rawImage,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'categoryId': categoryId,
    'categoryName': categoryName,
    'price': price,
    'originalPrice': originalPrice,
    'durationMinutes': durationMinutes,
    'rating': rating,
    'reviewsCount': reviewsCount,
    'description': description,
    'inclusions': inclusions,
    'badge': badge,
    'imageUrl': imageUrl,
  };
}
