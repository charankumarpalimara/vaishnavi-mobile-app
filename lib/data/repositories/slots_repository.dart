import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';
import '../../models/slot_availability.dart';

class SlotsRepository {
  final ApiClient _apiClient;

  SlotsRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient.instance;

  /// Fetches date-wise slot availability for a given month and year
  Future<List<DateAvailabilityItem>> getMonthlyAvailability({
    required int month,
    required int year,
  }) async {
    final response = await _apiClient.get<List<DateAvailabilityItem>>(
      ApiEndpoints.slotsAvailability,
      queryParams: {
        'month': month.toString().padLeft(2, '0'),
        'year': year.toString(),
      },
      fromJson: (rawData) {
        if (rawData is List) {
          return rawData
              .map((item) =>
                  DateAvailabilityItem.fromJson(item as Map<String, dynamic>))
              .toList();
        }
        return <DateAvailabilityItem>[];
      },
    );

    if (response.success && response.data != null) {
      return response.data!;
    }

    return <DateAvailabilityItem>[];
  }
}
