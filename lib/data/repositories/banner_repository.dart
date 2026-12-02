import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';
import '../../models/banner_item.dart';

/// Repository that handles dynamic network retrieval for banners
class BannerRepository {
  final ApiClient _apiClient;

  BannerRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient.instance;

  /// Fetches active dynamic banners for a specific screen (e.g. 'mobile_auth', 'mobile_home')
  Future<List<BannerItem>> getBanners({
    String platform = 'mobile',
    String screen = 'mobile_auth',
  }) async {
    final response = await _apiClient.get<List<BannerItem>>(
      ApiEndpoints.banners,
      queryParams: {
        'platform': platform,
        'screen': screen,
      },
      fromJson: (rawData) {
        if (rawData is List) {
          return rawData
              .map((item) => BannerItem.fromJson(item as Map<String, dynamic>))
              .where((b) => b.isActive)
              .toList();
        }
        return <BannerItem>[];
      },
    );

    if (response.success && response.data != null) {
      final list = List<BannerItem>.from(response.data!);
      list.sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
      return list;
    }

    return <BannerItem>[];
  }
}
