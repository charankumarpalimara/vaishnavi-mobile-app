import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/bookings_repository.dart';
import '../models/booking_item.dart';
import 'auth_provider.dart';

/// Provider exposing the BookingsRepository
final bookingsRepositoryProvider = Provider<BookingsRepository>((ref) {
  return BookingsRepository();
});

/// Loading state for bookings fetch
final bookingsLoadingProvider = StateProvider<bool>((ref) => false);

/// State notifier managing the reactive list of bookings from the backend API
class BookingsNotifier extends Notifier<List<BookingItem>> {
  @override
  List<BookingItem> build() {
    // Clear bookings on logout; MyBookingsScreen triggers refreshBookings() when opened
    ref.watch(authProvider);
    return const [];
  }

  bool _isFetching = false;

  /// Fetch latest bookings for the authenticated user from GET /api/user/bookings/my
  Future<void> refreshBookings() async {
    if (_isFetching) return;
    _isFetching = true;
    ref.read(bookingsLoadingProvider.notifier).state = true;
    try {
      final repo = ref.read(bookingsRepositoryProvider);
      final remoteList = await repo.getBookings();
      state = remoteList;
    } catch (_) {
      // Preserve current state if fetch fails
    } finally {
      _isFetching = false;
      ref.read(bookingsLoadingProvider.notifier).state = false;
    }
  }

  /// Add a newly created booking via API and update Riverpod state
  Future<BookingItem> addBooking(BookingItem booking) async {
    final created =
        await ref.read(bookingsRepositoryProvider).createBooking(booking);
    state = [created, ...state];
    return created;
  }

  /// Cancel an existing booking by its ID and notify API
  void cancelBooking(String bookingId) {
    state = state.map((b) {
      if (b.id == bookingId) {
        return b.copyWith(status: BookingStatus.cancelled);
      }
      return b;
    }).toList();
    ref.read(bookingsRepositoryProvider).cancelBooking(bookingId);
  }
}

/// Provider managing all bookings
final bookingsProvider =
    NotifierProvider<BookingsNotifier, List<BookingItem>>(
  BookingsNotifier.new,
);

/// Computed provider for upcoming / pending bookings
final upcomingBookingsProvider = Provider<List<BookingItem>>((ref) {
  final bookings = ref.watch(bookingsProvider);
  return bookings
      .where(
        (b) =>
            b.status == BookingStatus.pending ||
            b.status == BookingStatus.confirmed,
      )
      .toList();
});

/// Computed provider for past / completed / cancelled bookings
final pastBookingsProvider = Provider<List<BookingItem>>((ref) {
  final bookings = ref.watch(bookingsProvider);
  return bookings
      .where(
        (b) =>
            b.status == BookingStatus.completed ||
            b.status == BookingStatus.cancelled,
      )
      .toList();
});
