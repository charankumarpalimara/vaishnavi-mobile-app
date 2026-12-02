import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/home_repository.dart';
import '../models/home_item.dart';

/// Provider exposing HomeRepository
final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepository();
});

/// Selected category filter for HomeScreen
final homeSelectedCategoryProvider = StateProvider<String>((ref) => 'all');

/// Pagination limit for services on HomeScreen
final homeLimitProvider = StateProvider<int>((ref) => 10);

/// Auto-dispose provider fetching banners, categories, and services via GET /api/user/home
final homeDataProvider = FutureProvider.autoDispose<HomeItem>((ref) async {
  final repo = ref.watch(homeRepositoryProvider);
  final category = ref.watch(homeSelectedCategoryProvider);
  final limit = ref.watch(homeLimitProvider);

  final results = await Future.wait<dynamic>([
    repo.getHomeData(
      platform: 'mobile',
      screen: 'mobile_home',
      category: category,
      limit: limit,
    ),
    Future<void>.delayed(const Duration(seconds: 1)),
  ]);

  return results[0] as HomeItem;
});
