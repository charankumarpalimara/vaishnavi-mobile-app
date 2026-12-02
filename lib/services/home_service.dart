import '../data/repositories/home_repository.dart';
import '../models/home_item.dart';

/// Service wrapper around HomeRepository
class HomeService {
  static final HomeRepository _repo = HomeRepository();

  static Future<HomeItem> fetchHomeData({
    String platform = 'mobile',
    String screen = 'mobile_home',
    String? category,
    String? search,
    int? limit,
  }) async {
    return _repo.getHomeData(
      platform: platform,
      screen: screen,
      category: category,
      search: search,
      limit: limit,
    );
  }
}
