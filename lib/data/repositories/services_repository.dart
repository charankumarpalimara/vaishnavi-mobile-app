import 'package:flutter/foundation.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';
import '../../models/category_item.dart';
import '../../models/service_item.dart';
import '../services_data.dart';

/// Repository handling services and categories data fetching with resilient offline caching
class ServicesRepository {
  final ApiClient _apiClient;

  // In-memory cache preserving last successfully fetched items for offline mode
  static List<CategoryItem> _cachedCategories = [];
  static final Map<String, List<ServiceItem>> _cachedServices = {};

  static List<CategoryItem> get cachedCategories => _cachedCategories;
  static Map<String, List<ServiceItem>> get cachedServices => _cachedServices;

  ServicesRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient.instance;

  /// Fetches services list from API with category and search filter, falling back to cache when offline
  Future<List<ServiceItem>> getServices({
    String? categoryId,
    String? search,
    int limit = 10,
  }) async {
    final cleanCategory = (categoryId != null && categoryId.trim().isNotEmpty)
        ? categoryId.trim()
        : 'all';
    final cleanSearch = (search ?? '').trim();
    final cacheKey = cleanSearch.isEmpty
        ? cleanCategory
        : '$cleanCategory::${cleanSearch.toLowerCase()}';

    final queryParams = <String, String>{
      'limit': limit.toString(),
      'category': cleanCategory,
      if (cleanSearch.isNotEmpty) 'search': cleanSearch,
    };

    try {
      final response = await _apiClient.get<List<ServiceItem>>(
        ApiEndpoints.services,
        queryParams: queryParams,
        fromJson: (rawData) {
          if (rawData is List) {
            return rawData
                .map(
                  (item) => ServiceItem.fromJson(item as Map<String, dynamic>),
                )
                .toList();
          }
          return <ServiceItem>[];
        },
      );

      if (response.success && response.data != null) {
        debugPrint(
          '📦 [ServicesRepository] Services loaded dynamically: ${response.data!.length} items for category=$cleanCategory search=$cleanSearch',
        );
        _cachedServices[cacheKey] = response.data!;
        return response.data!;
      }
    } catch (e) {
      debugPrint('⚠️ [ServicesRepository] API services error: $e');
    }

    // Return cached services for this key if offline
    if (_cachedServices.containsKey(cacheKey) &&
        _cachedServices[cacheKey]!.isNotEmpty) {
      debugPrint(
        '📦 [ServicesRepository] Offline: Returning ${_cachedServices[cacheKey]!.length} cached services for $cacheKey',
      );
      return _cachedServices[cacheKey]!;
    }

    // Fallback to cached category services or bundled services matching category & search when offline
    final sourceList = _cachedServices[cleanCategory]?.isNotEmpty == true
        ? _cachedServices[cleanCategory]!
        : kServices;
    final lowerSearch = cleanSearch.toLowerCase();
    final fallback = sourceList.where((s) {
      final matchesCategory = cleanCategory == 'all' ||
          s.categoryId.toLowerCase() == cleanCategory.toLowerCase();
      final matchesSearch = lowerSearch.isEmpty ||
          s.title.toLowerCase().contains(lowerSearch) ||
          s.description.toLowerCase().contains(lowerSearch) ||
          s.categoryName.toLowerCase().contains(lowerSearch);
      return matchesCategory && matchesSearch;
    }).toList();
    debugPrint(
      '📦 [ServicesRepository] Offline: Returning ${fallback.length} bundled services for $cleanCategory',
    );
    return fallback;
  }

  /// Fetches categories list from API, falling back to cache when offline
  Future<List<CategoryItem>> getCategories() async {
    try {
      final response = await _apiClient.get<List<CategoryItem>>(
        ApiEndpoints.categories,
        queryParams: {'limit': '50'},
        fromJson: (rawData) {
          if (rawData is List) {
            return rawData
                .map(
                  (item) => CategoryItem.fromJson(item as Map<String, dynamic>),
                )
                .toList();
          }
          return <CategoryItem>[];
        },
      );

      if (response.success &&
          response.data != null &&
          response.data!.isNotEmpty) {
        debugPrint(
          '📦 [ServicesRepository] Categories loaded dynamically: ${response.data!.length} items',
        );
        _cachedCategories = response.data!;
        return _cachedCategories;
      }
    } catch (e) {
      debugPrint('⚠️ [ServicesRepository] API categories error: $e');
    }

    // Return cached categories if available (e.g. offline)
    if (_cachedCategories.isNotEmpty) {
      debugPrint(
        '📦 [ServicesRepository] Offline: Returning ${_cachedCategories.length} cached categories',
      );
      return _cachedCategories;
    }

    // Fallback to bundled categories when offline and no remote cache exists yet
    debugPrint(
      '📦 [ServicesRepository] Offline: Returning ${kCategories.length} bundled categories',
    );
    return kCategories;
  }

  /// Fetches complete details for a single service by ID (supports both custom id & MongoDB _id)
  Future<ServiceItem?> getServiceById(String serviceId) async {
    final cleanId = serviceId.trim();
    if (cleanId.isEmpty) return null;

    final response = await _apiClient.get<ServiceItem>(
      '${ApiEndpoints.services}/$cleanId',
      fromJson: (rawData) =>
          ServiceItem.fromJson(rawData as Map<String, dynamic>),
    );

    if (response.success && response.data != null) {
      return response.data;
    }
    return null;
  }
}
