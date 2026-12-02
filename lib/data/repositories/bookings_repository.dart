import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';
import '../../models/booking_item.dart';
import '../../services/auth_service.dart';

/// Repository that coordinates bookings network requests with local state
class BookingsRepository {
  final ApiClient _apiClient;

  BookingsRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient.instance;

  /// Fetches bookings for current user from API
  Future<List<BookingItem>> getBookings() async {
    try {
      final endpoint = AuthService.instance.isLoggedIn
          ? '${ApiEndpoints.userBookings}/my'
          : '${ApiEndpoints.bookings}/my';
      final response = await _apiClient.get<List<BookingItem>>(
        endpoint,
        fromJson: (rawData) {
          if (rawData is List) {
            return rawData
                .map((b) => BookingItem.fromJson(b as Map<String, dynamic>))
                .toList();
          }
          return <BookingItem>[];
        },
      );

      if (response.success && response.data != null) {
        return response.data!;
      }
    } catch (_) {
      // Return empty list on network error
    }

    return <BookingItem>[];
  }

  /// Sends a new booking to backend API (/api/user/bookings when authenticated)
  Future<BookingItem> createBooking(BookingItem booking) async {
    final endpoint = AuthService.instance.isLoggedIn
        ? ApiEndpoints.userBookings
        : ApiEndpoints.bookings;

    final response = await _apiClient.post<BookingItem>(
      endpoint,
      body: booking.toJson(),
      fromJson: (rawData) =>
          BookingItem.fromJson(rawData as Map<String, dynamic>),
    );

    if (response.success && response.data != null) {
      return response.data!;
    }

    throw Exception(
      response.message ?? 'Could not create booking. Please try again.',
    );
  }

  /// Cancels an existing booking
  Future<bool> cancelBooking(String bookingId) async {
    try {
      final response = await _apiClient.patch(
        '${ApiEndpoints.bookings}/$bookingId',
        body: {'status': 'Cancelled'},
      );
      return response.success;
    } catch (_) {
      return false;
    }
  }
}
