class BannerItem {
  final String id;
  final String title;
  final String? subtitle;
  final String? badge;
  final String? discountText;
  final String imageUrl;
  final String? linkUrl;
  final String? buttonText;
  final String platform;
  final String screen;
  final int displayOrder;
  final bool isActive;

  const BannerItem({
    required this.id,
    required this.title,
    this.subtitle,
    this.badge,
    this.discountText,
    required this.imageUrl,
    this.linkUrl,
    this.buttonText,
    this.platform = 'mobile',
    this.screen = 'mobile_auth',
    this.displayOrder = 0,
    this.isActive = true,
  });

  bool get isAsset => imageUrl.startsWith('assets/');

  factory BannerItem.fromJson(Map<String, dynamic> json) {
    return BannerItem(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      subtitle: json['subtitle']?.toString(),
      badge: json['badge']?.toString(),
      discountText: json['discountText']?.toString(),
      imageUrl: json['imageUrl']?.toString() ??
          json['image']?.toString() ??
          '',
      linkUrl: json['linkUrl']?.toString(),
      buttonText: json['buttonText']?.toString(),
      platform: json['platform']?.toString() ?? 'mobile',
      screen: json['screen']?.toString() ?? 'mobile_auth',
      displayOrder: (json['displayOrder'] as num?)?.toInt() ?? 0,
      isActive: json['isActive'] == null
          ? true
          : (json['isActive'] == true || json['isActive'] == 'true'),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'badge': badge,
        'discountText': discountText,
        'imageUrl': imageUrl,
        'linkUrl': linkUrl,
        'buttonText': buttonText,
        'platform': platform,
        'screen': screen,
        'displayOrder': displayOrder,
        'isActive': isActive,
      };
}
