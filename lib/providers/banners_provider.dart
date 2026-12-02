import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/banner_repository.dart';
import '../models/banner_item.dart';

/// Provider exposing the BannerRepository
final bannerRepositoryProvider = Provider<BannerRepository>((ref) {
  return BannerRepository();
});

/// Auto-dispose future provider so banners are fetched freshly whenever LoginScreen opens
final authBannersProvider = FutureProvider.autoDispose<List<BannerItem>>((ref) async {
  final repository = ref.watch(bannerRepositoryProvider);
  return await repository.getBanners(platform: 'mobile', screen: 'mobile_auth');
});

/// Auto-dispose future provider so home banners are fetched freshly whenever HomeScreen opens
final homeBannersProvider = FutureProvider.autoDispose<List<BannerItem>>((ref) async {
  final repository = ref.watch(bannerRepositoryProvider);
  return await repository.getBanners(platform: 'mobile', screen: 'mobile_home');
});
