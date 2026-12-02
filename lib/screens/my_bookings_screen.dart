import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/booking_item.dart';
import '../providers/bookings_provider.dart';
import '../providers/navigation_provider.dart';
import '../services/url_service.dart';
import '../data/services_data.dart';
import '../theme/app_theme.dart';
import '../widgets/booking_card.dart';
import '../widgets/beauty_loader.dart';
import '../widgets/offline_placeholder.dart';
import '../providers/connectivity_provider.dart';

class MyBookingsScreen extends ConsumerStatefulWidget {
  final List<BookingItem>? bookings;
  final VoidCallback? onBookNewTap;

  const MyBookingsScreen({
    super.key,
    this.bookings,
    this.onBookNewTap,
  });

  @override
  ConsumerState<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends ConsumerState<MyBookingsScreen> {
  // 'upcoming' by default, or 'all' if no upcoming
  String _activeFilter = 'upcoming';

  Future<void> _handleRefresh() async {
    await ref.read(bookingsProvider.notifier).refreshBookings();
  }

  List<BookingItem> get _allBookings =>
      widget.bookings ?? ref.watch(bookingsProvider);

  @override
  void initState() {
    super.initState();
    _activeFilter = 'all';
    if (widget.bookings == null) {
      Future.microtask(
        () => ref.read(bookingsProvider.notifier).refreshBookings(),
      );
    }
  }

  void _onBookNew() {
    if (widget.onBookNewTap != null) {
      widget.onBookNewTap!();
    } else {
      ref.read(navigationProvider.notifier).navigateToServices();
    }
  }

  int get _upcomingCount => _allBookings
      .where(
        (b) =>
            b.status == BookingStatus.pending ||
            b.status == BookingStatus.confirmed,
      )
      .length;

  int get _completedCount =>
      _allBookings.where((b) => b.status == BookingStatus.completed).length;

  List<BookingItem> get _filteredBookings {
    if (_activeFilter == 'upcoming') {
      return _allBookings
          .where(
            (b) =>
                b.status == BookingStatus.pending ||
                b.status == BookingStatus.confirmed,
          )
          .toList();
    }
    if (_activeFilter == 'completed') {
      return _allBookings
          .where((b) => b.status == BookingStatus.completed)
          .toList();
    }
    return _allBookings;
  }

  @override
  Widget build(BuildContext context) {
    final bookings = _filteredBookings;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text('My Appointments'),
        actions: [
          OutlinedButton.icon(
            onPressed: _onBookNew,
            icon: const Icon(Icons.add, size: 14, color: AppTheme.primary),
            label: const Text(
              'Book New',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: AppTheme.primary,
              ),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              side: const BorderSide(color: AppTheme.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(width: 14),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Sliding Segmented Filter (Upcoming | Completed | All)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                child: _buildFilterSegmentedControl(),
              ),

              // 2. Bookings List, Loading, or Clean Empty State
              Expanded(
                child: BeautyRefreshIndicator(
                  onRefresh: _handleRefresh,
                  refreshMessage: 'Refreshing appointment schedule...',
                  child: (ref.watch(bookingsLoadingProvider) &&
                          bookings.isEmpty)
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AppTheme.primary,
                            strokeWidth: 2.2,
                          ),
                        )
                      : bookings.isEmpty
                          ? (ref.watch(isOfflineProvider)
                              ? OfflinePlaceholder(
                                  title: 'You are currently offline',
                                  message:
                                      'Connect to the internet to load your appointment history.',
                                  onRetry: () => ref
                                      .read(bookingsProvider.notifier)
                                      .refreshBookings(),
                                )
                              : SingleChildScrollView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 40,
                                    ),
                                    child: _buildEmptyState(),
                                  ),
                                ))
                          : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                          itemCount: bookings.length + 1,
                          separatorBuilder: (_, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (ctx, idx) {
                            // Support Helpline Footer at the end of the list
                            if (idx == bookings.length) {
                              return _buildHelpFooter();
                            }
                            return BookingCard(booking: bookings[idx]);
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // 1. SLIDING SEGMENTED CONTROL (Upcoming | Completed | All)
  // ===========================================================================
  Widget _buildFilterSegmentedControl() {
    return Container(
      height: 40,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F3F1),
        borderRadius: BorderRadius.circular(22),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tabWidth = constraints.maxWidth / 3;

          Alignment align;
          if (_activeFilter == 'upcoming') {
            align = Alignment.centerLeft;
          } else if (_activeFilter == 'completed') {
            align = Alignment.center;
          } else {
            align = Alignment.centerRight;
          }

          return Stack(
            children: [
              // Single sliding active pill
              AnimatedAlign(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                alignment: align,
                child: Container(
                  width: tabWidth,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.07),
                        blurRadius: 4,
                        offset: const Offset(0, 1.5),
                      ),
                    ],
                  ),
                ),
              ),

              // 3 Distinct Clickable Tabs
              Row(
                children: [
                  _buildTab('upcoming', 'Upcoming ($_upcomingCount)'),
                  _buildTab('completed', 'Done ($_completedCount)'),
                  _buildTab('all', 'All (${_allBookings.length})'),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTab(String filterKey, String label) {
    final isSelected = _activeFilter == filterKey;
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            if (_activeFilter != filterKey) {
              setState(() => _activeFilter = filterKey);
            }
          },
          child: Container(
            alignment: Alignment.center,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // 2. LUXURY EMPTY STATE
  // ===========================================================================
  Widget _buildEmptyState() {
    String title = 'No Upcoming Appointments';
    String desc =
        'Ready for doorstep salon care? Book bridal makeup, facials, waxing, and saree draping with specialist Anusha in Hyderabad.';

    if (_activeFilter == 'completed') {
      title = 'No Completed Appointments';
      desc =
          'Once your beauty service is completed, it will appear here in your service history.';
    } else if (_activeFilter == 'all' && _allBookings.isEmpty) {
      title = 'No Bookings Yet';
      desc =
          'Choose from our premium doorstep salon services and enjoy salon-grade pampering at your home.';
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppTheme.primaryLight,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppTheme.primary.withValues(alpha: 0.15),
                ),
              ),
              child: const Icon(
                Icons.calendar_month_outlined,
                size: 32,
                color: AppTheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppTheme.textPrimary,
                fontFamily: 'serif',
              ),
            ),
            const SizedBox(height: 6),
            Text(
              desc,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: AppTheme.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _onBookNew,
              icon: const Icon(Icons.spa_outlined, size: 16),
              label: const Text(
                'Explore Services & Book Now',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 13,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                elevation: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // 3. SUPPORT HELPLINE FOOTER
  // ===========================================================================
  Widget _buildHelpFooter() {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAF9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border.withValues(alpha: 0.7)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.headset_mic_outlined,
            size: 18,
            color: AppTheme.primary,
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Need to reschedule or have questions?',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textPrimary,
                  ),
                ),
                SizedBox(height: 1),
                Text(
                  'Call or WhatsApp Lead Artist Anusha directly',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w400,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: () => UrlService.callPhone(BusinessInfo.phone1),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              side: const BorderSide(color: AppTheme.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            child: const Text(
              'Call Help',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppTheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
