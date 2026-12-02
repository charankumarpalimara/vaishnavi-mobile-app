import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/services_repository.dart';
import '../data/services_data.dart';
import '../models/category_item.dart';
import '../models/service_item.dart';

/// Provider exposing ServicesRepository
final servicesRepositoryProvider = Provider<ServicesRepository>((ref) {
  return ServicesRepository();
});

/// Default pagination limit for services (starts at 10)
final servicesLimitProvider = StateProvider<int>((ref) => 10);

/// Asynchronous provider fetching services from API
final asyncServicesProvider = FutureProvider<List<ServiceItem>>((ref) async {
  final repo = ref.watch(servicesRepositoryProvider);
  final limit = ref.watch(servicesLimitProvider);
  return await repo.getServices(limit: limit);
});

/// Asynchronous provider fetching services from API by category ID with pagination limit
final asyncServicesByCategoryProvider =
    FutureProvider.family<List<ServiceItem>, String>((ref, categoryId) async {
  final repo = ref.watch(servicesRepositoryProvider);
  final limit = ref.watch(servicesLimitProvider);
  return await repo.getServices(categoryId: categoryId, limit: limit);
});

/// Asynchronous provider fetching services from API by category + search query with pagination limit
final asyncCatalogServicesProvider = FutureProvider.family<
    List<ServiceItem>,
    ({String categoryId, String search})>((ref, params) async {
  final repo = ref.watch(servicesRepositoryProvider);
  final limit = ref.watch(servicesLimitProvider);
  return await repo.getServices(
    categoryId: params.categoryId,
    search: params.search,
    limit: limit,
  );
});

/// Auto-dispose provider fetching complete details of a single service by ID
final serviceByIdProvider = FutureProvider.autoDispose
    .family<ServiceItem?, String>((ref, serviceId) async {
  final repo = ref.watch(servicesRepositoryProvider);
  return await repo.getServiceById(serviceId);
});

/// Asynchronous provider fetching categories from API
final asyncCategoriesProvider =
    FutureProvider<List<CategoryItem>>((ref) async {
  final repo = ref.watch(servicesRepositoryProvider);
  return await repo.getCategories();
});

/// Reactive provider for services (pure dynamic from API)
final servicesProvider = Provider<List<ServiceItem>>((ref) {
  final asyncServices = ref.watch(asyncServicesProvider);
  return asyncServices.value ?? const [];
});

/// Reactive provider for categories (with resilient offline support)
final categoriesProvider = Provider<List<CategoryItem>>((ref) {
  final asyncCategories = ref.watch(asyncCategoriesProvider);
  final list = asyncCategories.value ?? ServicesRepository.cachedCategories;
  final effectiveList = list.isNotEmpty ? list : kCategories;

  // Ensure "All Services" category is always present at index 0 for easy filtering
  if (effectiveList.any((c) => c.id == 'all')) {
    return effectiveList;
  }

  return [
    const CategoryItem(
      id: 'all',
      name: 'All Services',
      description: 'Browse all salon, bridal and grooming services',
      iconKey: 'sparkles',
      imageUrl:
          'https://images.unsplash.com/photo-1560066984-138dadb4c035?auto=format&fit=crop&w=400&q=80',
    ),
    ...effectiveList,
  ];
});

/// Provider for selected category filter (e.g. 'all', 'hair', 'facials')
final selectedCategoryProvider = StateProvider<String>((ref) => 'all');

/// Provider for current search query
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Computed provider for filtered services based on selected category & search query
final filteredServicesProvider = Provider<List<ServiceItem>>((ref) {
  final category = ref.watch(selectedCategoryProvider);
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  final allServices = ref.watch(servicesProvider);

  return allServices.where((s) {
    final matchesCategory = category == 'all' || s.categoryId == category;
    final matchesQuery = query.isEmpty ||
        s.title.toLowerCase().contains(query) ||
        s.description.toLowerCase().contains(query) ||
        s.categoryName.toLowerCase().contains(query);
    return matchesCategory && matchesQuery;
  }).toList();
});

/// Computed provider for popular services
final popularServicesProvider = Provider<List<ServiceItem>>((ref) {
  final all = ref.watch(servicesProvider);
  return all.where((s) => s.badge != null || s.rating >= 4.8).toList();
});
