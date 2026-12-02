import 'banner_item.dart';
import 'category_item.dart';
import 'service_item.dart';

class HomeItem {
  final List<BannerItem> banners;
  final List<CategoryItem> categories;
  final List<ServiceItem> services;

  const HomeItem({
    required this.banners,
    required this.categories,
    required this.services,
  });

  const HomeItem.empty()
    : banners = const [],
      categories = const [],
      services = const [];

  factory HomeItem.fromJson(Map<String, dynamic> json) {
    final rawBanners = json['banners'] as List? ?? const [];
    final rawCategories = json['categories'] as List? ?? const [];
    final rawServices = json['services'] as List? ?? const [];

    final banners =
        rawBanners
            .whereType<Map<String, dynamic>>()
            .map(BannerItem.fromJson)
            .toList()
          ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

    final categories = rawCategories
        .whereType<Map<String, dynamic>>()
        .map(CategoryItem.fromJson)
        .toList();

    final services = rawServices
        .whereType<Map<String, dynamic>>()
        .map(ServiceItem.fromJson)
        .toList();

    return HomeItem(
      banners: banners,
      categories: categories,
      services: services,
    );
  }

  Map<String, dynamic> toJson() => {
    'banners': banners.map((b) => b.toJson()).toList(),
    'categories': categories.map((c) => c.toJson()).toList(),
    'services': services.map((s) => s.toJson()).toList(),
  };
}
