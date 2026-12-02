import '../data/repositories/banner_repository.dart';
import '../models/banner_item.dart';

/// Service wrapper around BannerRepository for backward compatibility
class BannerService {
  static final BannerRepository _repo = BannerRepository();

  static Future<List<BannerItem>> fetchAuthBanners() async {
    return _repo.getBanners(screen: 'mobile_auth');
  }
}
