import 'package:flutter/foundation.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';
import '../../models/category_item.dart';
import '../../models/service_item.dart';

/// Repository handling services and categories data fetching from the live API
class ServicesRepository {
  final ApiClient _apiClient;

  ServicesRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient.instance;

  /// Fetches services list from API with category and search filter
  Future<List<ServiceItem>> getServices({
    String? categoryId,
    String? search,
    int limit = 10,
  }) async {
    final cleanCategory = (categoryId != null && categoryId.trim().isNotEmpty)
        ? categoryId.trim()
        : 'all';
    final cleanSearch = (search ?? '').trim();

    final queryParams = <String, String>{
      'limit': limit.toString(),
      'category': cleanCategory,
      if (cleanSearch.isNotEmpty) 'search': cleanSearch,
    };

    final response = await _apiClient.get<List<ServiceItem>>(
      ApiEndpoints.services,
      queryParams: queryParams,
      fromJson: (rawData) {
        if (rawData is List) {
          return rawData
              .map((item) => ServiceItem.fromJson(item as Map<String, dynamic>))
              .toList();
        }
        return <ServiceItem>[];
      },
    );

    if (response.success && response.data != null) {
      debugPrint(
        '📦 [ServicesRepository] Services loaded dynamically: ${response.data!.length} items for category=$cleanCategory search=$cleanSearch',
      );
      return response.data!;
    }

    throw Exception(
      response.message ?? 'Failed to load services. Please try again.',
    );
  }

  /// Fetches categories list from API
  Future<List<CategoryItem>> getCategories() async {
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

    if (response.success && response.data != null) {
      debugPrint(
        '📦 [ServicesRepository] Categories loaded dynamically: ${response.data!.length} items',
      );
      return response.data!;
    }

    throw Exception(
      response.message ?? 'Failed to load categories. Please try again.',
    );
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
