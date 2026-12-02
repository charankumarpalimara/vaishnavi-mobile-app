import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';
import '../../models/home_item.dart';

/// Repository that fetches aggregated home data (banners, categories, services)
class HomeRepository {
  final ApiClient _apiClient;

  HomeRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient.instance;

  Future<HomeItem> getHomeData({
    String platform = 'mobile',
    String screen = 'mobile_home',
    String? category,
    String? search,
    int? limit,
  }) async {
    final queryParams = <String, String>{
      'platform': platform,
      'screen': screen,
    };

    if (category != null && category.isNotEmpty && category != 'all') {
      queryParams['category'] = category;
    }
    if (search != null && search.trim().isNotEmpty) {
      queryParams['search'] = search.trim();
    }
    if (limit != null) {
      queryParams['limit'] = limit.toString();
    }

    final response = await _apiClient.get<HomeItem>(
      ApiEndpoints.homeFetchApi,
      queryParams: queryParams,
      fromJson: (rawData) {
        if (rawData is Map<String, dynamic>) {
          return HomeItem.fromJson(rawData);
        }
        return const HomeItem.empty();
      },
    );

    if (response.success && response.data != null) {
      return response.data!;
    }

    throw Exception(
      response.message ?? 'Failed to load home data. Please try again.',
    );
  }
}
