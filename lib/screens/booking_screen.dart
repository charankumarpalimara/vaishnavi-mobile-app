import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/service_item.dart';
import '../models/booking_item.dart';
import '../models/slot_availability.dart';
import '../data/services_data.dart';
import '../providers/bookings_provider.dart';
import '../providers/navigation_provider.dart';
import '../providers/services_provider.dart';
import '../providers/slots_provider.dart';
import '../services/auth_service.dart';
import '../services/url_service.dart';
import '../theme/app_theme.dart';

class BookingScreen extends ConsumerStatefulWidget {
  final String? serviceId;
  final ServiceItem? initialService;
  final Function(BookingItem)? onBookingCreated;

  const BookingScreen({
    super.key,
    this.serviceId,
    this.initialService,
    this.onBookingCreated,
  });

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  late ServiceItem _selectedService;
  bool _isFetchingService = false;
  bool _isSubmittingBooking = false;
  bool _isDoorstep = true;
  DateTime _selectedDate = DateTime.now();
  String _selectedSlot = '';

  final Map<String, DateAvailabilityItem> _availabilityByDate = {};
  final Set<String> _loadedMonths = {};
  bool _isLoadingSlots = false;

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();

  bool _isEditingDetails = false;

  @override
  void initState() {
    super.initState();
    _selectedService = widget.initialService ?? kServices.first;

    final targetId = widget.serviceId ?? widget.initialService?.apiId;
    if (targetId != null && targetId.isNotEmpty) {
      Future.microtask(() => _fetchServiceDetails(targetId));
    }

    Future.microtask(() {
      final now = DateTime.now();
      _fetchMonthAvailability(now.month, now.year);
      final twoWeeksLater = now.add(const Duration(days: 14));
      if (twoWeeksLater.month != now.month || twoWeeksLater.year != now.year) {
        _fetchMonthAvailability(twoWeeksLater.month, twoWeeksLater.year);
      }
    });

    final user = AuthService.instance.currentUser;
    if (user != null) {
      _nameController.text = user.name;
      _phoneController.text = user.phone;
      if (user.address != null && user.address!.isNotEmpty) {
        _addressController.text = user.address!;
      }
      if (user.notes != null && user.notes!.isNotEmpty) {
        _notesController.text = user.notes!;
      }
      _isEditingDetails = false;
    } else {
      _addressController.text = 'Bahadurpally, Hyderabad';
      _isEditingDetails = true;
    }
  }

  Future<void> _fetchServiceDetails(String serviceId) async {
    if (!mounted) return;
    setState(() => _isFetchingService = true);
    try {
      final fetched = await ref
          .read(servicesRepositoryProvider)
          .getServiceById(serviceId);
      if (fetched != null && mounted) {
        setState(() => _selectedService = fetched);
      }
    } catch (_) {
      // Keep initialService if network request fails
    } finally {
      if (mounted) {
        setState(() => _isFetchingService = false);
      }
    }
  }

  String _monthKey(int month, int year) =>
      '$year-${month.toString().padLeft(2, '0')}';

  Future<void> _fetchMonthAvailability(int month, int year) async {
    final key = _monthKey(month, year);
    if (_loadedMonths.contains(key)) return;
    _loadedMonths.add(key);

    if (mounted) setState(() => _isLoadingSlots = true);
    try {
      final items = await ref
          .read(slotsRepositoryProvider)
          .getMonthlyAvailability(month: month, year: year);
      if (!mounted) return;
      setState(() {
        for (final item in items) {
          _availabilityByDate[item.date] = item;
        }
        _syncSelectedSlotForDate(_selectedDate);
      });
    } catch (_) {
      _loadedMonths.remove(key);
    } finally {
      if (mounted) {
        setState(() => _isLoadingSlots = false);
      }
    }
  }

  void _syncSelectedSlotForDate(DateTime date) {
    final dateStr = DateFormat('yyyy-MM-dd').format(date);
    final dayInfo = _availabilityByDate[dateStr];
    if (dayInfo == null || !dayInfo.isAvailable || dayInfo.slots.isEmpty) {
      _selectedSlot = '';
      return;
    }

    final stillValid = dayInfo.slots.any(
      (s) => s.timeRange == _selectedSlot && s.isAvailable,
    );
    if (!stillValid) {
      final firstOpen = dayInfo.slots.where((s) => s.isAvailable).toList();
      _selectedSlot = firstOpen.isNotEmpty ? firstOpen.first.timeRange : '';
    }
  }

  void _onDateSelected(DateTime date) {
    setState(() {
      _selectedDate = date;
      _syncSelectedSlotForDate(date);
    });
    _fetchMonthAvailability(date.month, date.year);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  List<DateTime> _getUpcomingDays() {
    final now = DateTime.now();
    return List.generate(14, (i) => now.add(Duration(days: i)));
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Future<void> _pickCustomDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppTheme.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      _onDateSelected(picked);
    }
  }

  void _showServicePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Column(
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 10, bottom: 8),
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Select Service',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          fontFamily: 'serif',
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppTheme.border),
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final apiServices = ref.read(servicesProvider);
                      final pickerList = apiServices.isNotEmpty
                          ? apiServices
                          : kServices;
                      return ListView.separated(
                        controller: scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: pickerList.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = pickerList[index];
                          final isSelected = item.id == _selectedService.id;

                          return InkWell(
                            onTap: () {
                              setState(() => _selectedService = item);
                              Navigator.pop(ctx);
                              _fetchServiceDetails(item.apiId);
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppTheme.primaryLight
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? AppTheme.primary
                                      : AppTheme.border,
                                  width: isSelected ? 1.2 : 0.8,
                                ),
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: item.imageUrl != null
                                        ? Image.network(
                                            item.imageUrl!,
                                            width: 50,
                                            height: 50,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) =>
                                                _buildFallbackThumbnail(40),
                                          )
                                        : _buildFallbackThumbnail(40),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.title,
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w500,
                                            color: AppTheme.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          '${item.durationMinutes} mins • ${item.categoryName}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w400,
                                            color: AppTheme.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '₹${item.price}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: AppTheme.primary,
                                      fontFamily: 'serif',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _handleConfirmBooking() async {
    if (_isSubmittingBooking) return;
    if (_selectedSlot.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an available date and time slot.'),
          backgroundColor: AppTheme.error,
        ),
      );
      return;
    }

    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final address = _addressController.text.trim();
    final notes = _notesController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please provide your name'),
          backgroundColor: AppTheme.error,
        ),
      );
      return;
    }

    if (phone.isEmpty || phone.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please provide a valid 10-digit phone number'),
          backgroundColor: AppTheme.error,
        ),
      );
      return;
    }

    if (_isDoorstep && address.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your doorstep address in Hyderabad'),
          backgroundColor: AppTheme.error,
        ),
      );
      return;
    }

    final dateIso = DateFormat('yyyy-MM-dd').format(_selectedDate);
    final dateFormatted = DateFormat('EEE, d MMM yyyy').format(_selectedDate);

    final newBooking = BookingItem(
      id: 'bk-${DateTime.now().millisecondsSinceEpoch}',
      clientName: name,
      phone: phone,
      serviceType: _isDoorstep
          ? ServiceDeliveryType.homeVisit
          : ServiceDeliveryType.studioVisit,
      address: _isDoorstep ? address : BusinessInfo.address,
      date: dateIso,
      timeSlot: _selectedSlot,
      services: [
        BookingServiceLine(
          title: _selectedService.title,
          price: _selectedService.price,
          imageUrl: _selectedService.imageUrl,
        ),
      ],
      totalAmount: _selectedService.price,
      status: BookingStatus.pending,
      notes: notes.isNotEmpty ? notes : null,
      createdAt: DateTime.now().toIso8601String(),
    );

    String bookingId = newBooking.id;
    setState(() => _isSubmittingBooking = true);

    try {
      // Save booking via backend API & update Riverpod state
      final createdBooking = await ref
          .read(bookingsProvider.notifier)
          .addBooking(newBooking);
      bookingId = createdBooking.id;

      if (!mounted) return;

      // Refresh slot availability for this month so bookedCount updates
      _loadedMonths.remove(_monthKey(_selectedDate.month, _selectedDate.year));
      _fetchMonthAvailability(_selectedDate.month, _selectedDate.year);

      ref.read(navigationProvider.notifier).navigateToBookings();
      widget.onBookingCreated?.call(createdBooking);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: AppTheme.error,
          ),
        );
      }
      return;
    } finally {
      if (mounted) {
        setState(() => _isSubmittingBooking = false);
      }
    }

    if (!mounted) return;

    // Show Celebration Blast Confirmation Dialog
    HapticFeedback.mediumImpact();
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Booking Successful',
      barrierColor: Colors.black.withValues(alpha: 0.5),
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (ctx, animation, secondaryAnimation) {
        return _BookingSuccessBlastDialog(
          bookingId: bookingId,
          serviceTitle: _selectedService.title,
          dateFormatted: dateFormatted,
          selectedSlot: _selectedSlot,
          onDone: () {
            Navigator.pop(ctx);
            Navigator.pop(context);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Book Appointment'),
        actions: [
          IconButton(
            tooltip: 'Call Anusha',
            icon: const Icon(Icons.phone_outlined, size: 20),
            onPressed: () => UrlService.callPhone(BusinessInfo.phone1),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 6, 16, bottomPadding + 90),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. SERVICE SPOTLIGHT CARD
                _buildServiceSpotlight(),

                const SizedBox(height: 14),

                // 2. LOCATION SWITCHER (Doorstep vs Studio)
                _buildLocationSwitcher(),

                const SizedBox(height: 14),

                // 3. SCHEDULE: DATE & TIME IN ONE HARMONIOUS BLOCK
                _buildScheduleSection(),

                const SizedBox(height: 14),

                // 4. CLIENT & ADDRESS DETAILS
                _buildClientDetailsSection(),

                const SizedBox(height: 14),

                // 5. BILL BREAKDOWN
                _buildBillSummary(),

                const SizedBox(height: 14),

                // Reassurance Note
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      size: 14,
                      color: AppTheme.success,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Pay after service • Cash or UPI • No advance needed',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),

      // -----------------------------------------------------------------------
      // FLOATING DOCKED CHECKOUT BAR
      // -----------------------------------------------------------------------
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(
            top: BorderSide(color: AppTheme.border, width: 0.8),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        padding: EdgeInsets.fromLTRB(
          16,
          10,
          16,
          bottomPadding > 0 ? bottomPadding + 6 : 12,
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'TOTAL AMOUNT',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textMuted,
                      letterSpacing: 0.4,
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '₹${_selectedService.price}',
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.primary,
                          fontFamily: 'serif',
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.successLight,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'Pay after visit',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.success,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isSubmittingBooking
                      ? null
                      : _handleConfirmBooking,
                  icon: _isSubmittingBooking
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.event_available_outlined, size: 17),
                  label: Text(
                    _isSubmittingBooking ? 'Booking...' : 'Confirm Booking',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    elevation: 0,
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
  // 1. SERVICE SPOTLIGHT CARD (Clean, Soft, Non-clumsy)
  // ===========================================================================
  Widget _buildServiceSpotlight() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAF9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppTheme.border.withValues(alpha: 0.8),
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_isFetchingService) ...[
            const ClipRRect(
              borderRadius: BorderRadius.all(Radius.circular(4)),
              child: LinearProgressIndicator(
                minHeight: 2,
                color: AppTheme.primary,
                backgroundColor: AppTheme.primaryLight,
              ),
            ),
            const SizedBox(height: 8),
          ],
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: _selectedService.imageUrl != null
                    ? Image.network(
                        _selectedService.imageUrl!,
                        width: 62,
                        height: 62,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            _buildFallbackThumbnail(62),
                      )
                    : _buildFallbackThumbnail(62),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryLight,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            _selectedService.categoryName.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.primary,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                        if (_selectedService.badge != null &&
                            _selectedService.badge!.isNotEmpty) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.goldLight,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              _selectedService.badge!,
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _selectedService.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textPrimary,
                        fontFamily: 'serif',
                      ),
                    ),
                    const SizedBox(height: 3),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      children: [
                        Text(
                          '₹${_selectedService.price}',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primary,
                          ),
                        ),
                        if (_selectedService.originalPrice != null &&
                            _selectedService.originalPrice! >
                                _selectedService.price)
                          Text(
                            '₹${_selectedService.originalPrice}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppTheme.textMuted,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        Text(
                          '• ${_selectedService.durationMinutes} mins',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w400,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        Text(
                          '• ★ ${_selectedService.rating.toStringAsFixed(1)} (${_selectedService.reviewsCount})',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w400,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: _showServicePicker,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  side: const BorderSide(color: AppTheme.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Change',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.primary,
                  ),
                ),
              ),
            ],
          ),
          // if (_selectedService.description.isNotEmpty) ...[
          //   const SizedBox(height: 10),
          //   Text(
          //     _selectedService.description,
          //     style: const TextStyle(
          //       fontSize: 12,
          //       color: AppTheme.textSecondary,
          //       height: 1.4,
          //     ),
          //   ),
          // ],
          // if (_selectedService.inclusions.isNotEmpty) ...[
          //   const SizedBox(height: 8),
          //   const Divider(height: 1, color: AppTheme.border),
          //   const SizedBox(height: 8),
          //   Wrap(
          //     spacing: 10,
          //     runSpacing: 5,
          //     children: _selectedService.inclusions
          //         .map(
          //           (inc) => Row(
          //             mainAxisSize: MainAxisSize.min,
          //             children: [
          //               const Icon(
          //                 Icons.check_circle_outline,
          //                 size: 13,
          //                 color: AppTheme.success,
          //               ),
          //               const SizedBox(width: 4),
          //               Flexible(
          //                 child: Text(
          //                   inc,
          //                   style: const TextStyle(
          //                     fontSize: 11.5,
          //                     color: AppTheme.textPrimary,
          //                   ),
          //                 ),
          //               ),
          //             ],
          //           ),
          //         )
          //         .toList(),
          //   ),
          // ],
        ],
      ),
    );
  }

  Widget _buildFallbackThumbnail(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppTheme.primaryLight,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(Icons.spa_outlined, color: AppTheme.primary, size: 24),
    );
  }

  // ===========================================================================
  // 2. LOCATION SEGMENTED SWITCHER (Doorstep vs Studio)
  // ===========================================================================
  Widget _buildLocationSwitcher() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppTheme.border.withValues(alpha: 0.8),
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Service Type',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),

          // Dual pill toggle with single sliding indicator
          Container(
            height: 42,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: const Color(0xFFF3EFEF),
              borderRadius: BorderRadius.circular(22),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final halfWidth = constraints.maxWidth / 2;
                return Stack(
                  children: [
                    // Single sliding active pill
                    AnimatedAlign(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeInOut,
                      alignment: _isDoorstep
                          ? Alignment.centerLeft
                          : Alignment.centerRight,
                      child: Container(
                        width: halfWidth,
                        height: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 4,
                              offset: const Offset(0, 1.5),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Two distinct clickable tabs over the slider
                    Row(
                      children: [
                        Expanded(
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: () {
                                if (!_isDoorstep) {
                                  setState(() => _isDoorstep = true);
                                }
                              },
                              child: Container(
                                alignment: Alignment.center,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.home_outlined,
                                      size: 15,
                                      color: _isDoorstep
                                          ? AppTheme.primary
                                          : AppTheme.textSecondary,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Doorstep Visit',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w500,
                                        color: _isDoorstep
                                            ? AppTheme.primary
                                            : AppTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: () {
                                if (_isDoorstep) {
                                  setState(() => _isDoorstep = false);
                                }
                              },
                              child: Container(
                                alignment: Alignment.center,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.storefront_outlined,
                                      size: 15,
                                      color: !_isDoorstep
                                          ? AppTheme.primary
                                          : AppTheme.textSecondary,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Visit Studio',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w500,
                                        color: !_isDoorstep
                                            ? AppTheme.primary
                                            : AppTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),

          if (_isDoorstep) ...[
            const SizedBox(height: 10),
            // Doorstep Highlight Note
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: AppTheme.primaryLight.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppTheme.primary.withValues(alpha: 0.15),
                  width: 0.8,
                ),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.home_work_outlined,
                    size: 16,
                    color: AppTheme.primary,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Certified artist Anusha visits your home with full sanitized kit. Doorstep travel is FREE.',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: AppTheme.primary,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            const SizedBox(height: 10),
            // Properly Highlighted Studio Location Card
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.goldLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.goldAccent.withValues(alpha: 0.7),
                  width: 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.goldAccent.withValues(alpha: 0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.storefront,
                            size: 16,
                            color: Color(0xFF8A6517),
                          ),
                          SizedBox(width: 6),
                          Text(
                            BusinessInfo.shortName,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF581C3C),
                              fontFamily: 'serif',
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.successLight,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: AppTheme.success.withValues(alpha: 0.3),
                          ),
                        ),
                        child: const Text(
                          'Open 7 AM - 9 PM',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.success,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.location_on,
                        size: 15,
                        color: AppTheme.primary,
                      ),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          BusinessInfo.address,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w400,
                            color: AppTheme.textPrimary,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: UrlService.openGoogleMaps,
                      icon: const Icon(
                        Icons.directions_outlined,
                        size: 15,
                        color: AppTheme.primary,
                      ),
                      label: const Text(
                        'Open in Google Maps Directions',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.primary,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        side: BorderSide(
                          color: AppTheme.primary.withValues(alpha: 0.5),
                          width: 0.9,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ===========================================================================
  // 3. SCHEDULE SECTION (Date strip + Time slot pills)
  // ===========================================================================
  Widget _buildScheduleSection() {
    final days = _getUpcomingDays();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppTheme.border.withValues(alpha: 0.8),
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Appointment Schedule',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DateFormat('EEEE, d MMM yyyy').format(_selectedDate),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      color: AppTheme.primary,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: _pickCustomDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3.5,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryLight,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.calendar_month,
                        size: 11,
                        color: AppTheme.primary,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Calendar',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Horizontal Date Strip
          SizedBox(
            height: 64,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: days.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (context, index) {
                final date = days[index];
                final dateKey = DateFormat('yyyy-MM-dd').format(date);
                final dayAvailability = _availabilityByDate[dateKey];
                final isDateUnavailable =
                    dayAvailability != null && !dayAvailability.isAvailable;
                final isSelected = _isSameDay(date, _selectedDate);
                final isToday = _isSameDay(date, DateTime.now());
                final dayLabel = isToday
                    ? 'TODAY'
                    : DateFormat('EEE').format(date).toUpperCase();
                final dayNumber = DateFormat('d').format(date);

                return GestureDetector(
                  onTap: () => _onDateSelected(date),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 52,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.primary
                          : const Color(0xFFFAFAF9),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected ? AppTheme.primary : AppTheme.border,
                        width: isSelected ? 1.2 : 0.8,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: AppTheme.primary.withValues(alpha: 0.25),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          dayLabel,
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w500,
                            color: isSelected
                                ? Colors.white.withValues(alpha: 0.9)
                                : AppTheme.textMuted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          dayNumber,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : isDateUnavailable
                                ? AppTheme.textMuted
                                : AppTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 14),

          // Time Slots Label
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Select Arrival Time',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
              ),
              if (_isLoadingSlots)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.8,
                    color: AppTheme.primary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),

          // Dynamic Time Slots from /api/slots/availability
          Builder(
            builder: (context) {
              final selectedKey = DateFormat(
                'yyyy-MM-dd',
              ).format(_selectedDate);
              final dayInfo = _availabilityByDate[selectedKey];

              if (_isLoadingSlots && dayInfo == null) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Loading available slots...',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                );
              }

              if (dayInfo == null || dayInfo.slots.isEmpty) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFAFAF9),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.border, width: 0.8),
                  ),
                  child: const Text(
                    'No slots released for this date yet. Please select another date.',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                );
              }

              if (dayInfo.isBlocked || !dayInfo.isStoreOpen) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.errorLight,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppTheme.error.withValues(alpha: 0.25),
                      width: 0.8,
                    ),
                  ),
                  child: Text(
                    dayInfo.isBlocked
                        ? (dayInfo.blockReason?.isNotEmpty == true
                              ? 'Unavailable: ${dayInfo.blockReason}'
                              : 'This date is blocked for bookings.')
                        : 'Salon is closed on ${dayInfo.dayOfWeek}.',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppTheme.error,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }

              return Wrap(
                spacing: 6,
                runSpacing: 6,
                children: dayInfo.slots.map((slot) {
                  final isSelected = _selectedSlot == slot.timeRange;
                  final canSelect = slot.isAvailable;

                  return GestureDetector(
                    onTap: canSelect
                        ? () => setState(() => _selectedSlot = slot.timeRange)
                        : null,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: !canSelect
                            ? const Color(0xFFF3F4F6)
                            : isSelected
                            ? AppTheme.primary
                            : const Color(0xFFFAFAF9),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: !canSelect
                              ? AppTheme.border
                              : isSelected
                              ? AppTheme.primary
                              : AppTheme.border,
                          width: isSelected ? 1.2 : 0.8,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            !canSelect
                                ? Icons.block
                                : isSelected
                                ? Icons.check
                                : Icons.access_time,
                            size: 11,
                            color: !canSelect
                                ? AppTheme.textMuted
                                : isSelected
                                ? Colors.white
                                : AppTheme.textMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            canSelect
                                ? slot.timeRange
                                : '${slot.timeRange} (Full)',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: !canSelect
                                  ? AppTheme.textMuted
                                  : isSelected
                                  ? Colors.white
                                  : AppTheme.textPrimary,
                              decoration: !canSelect
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 4. CLIENT & ADDRESS DETAILS (Adapts to Doorstep vs Studio)
  // ===========================================================================
  Widget _buildClientDetailsSection() {
    final user = AuthService.instance.currentUser;

    if (!_isDoorstep) {
      // -----------------------------------------------------------------------
      // VISIT STUDIO: Client Contact Info (Name, Phone & Optional Notes)
      // -----------------------------------------------------------------------
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppTheme.border.withValues(alpha: 0.8),
            width: 0.8,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your Contact Details',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    SizedBox(height: 1),
                    Text(
                      'For studio appointment confirmation',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w400,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
                if (user != null)
                  GestureDetector(
                    onTap: () =>
                        setState(() => _isEditingDetails = !_isEditingDetails),
                    child: Text(
                      _isEditingDetails ? 'Done' : 'Edit',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),

            // Client Contact Fields (No home address needed for studio visit)
            if (user != null && !_isEditingDetails) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAFAF9),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.border, width: 0.6),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.person_outline,
                      size: 14,
                      color: AppTheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _nameController.text.isNotEmpty
                          ? _nameController.text
                          : user.name,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '(${_phoneController.text.isNotEmpty ? _phoneController.text : user.phone})',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w400,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Your Full Name',
                  labelStyle: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                  prefixIcon: const Icon(Icons.person_outline, size: 16),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                decoration: InputDecoration(
                  labelText: '10-digit Phone Number',
                  labelStyle: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                  prefixIcon: const Icon(Icons.phone_outlined, size: 16),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 8),

            // Optional Special Requests
            TextFormField(
              controller: _notesController,
              decoration: InputDecoration(
                hintText: 'Special Requests / Notes for Anusha (optional)',
                hintStyle: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textMuted,
                ),
                prefixIcon: const Icon(Icons.edit_note_outlined, size: 18),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppTheme.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppTheme.border),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // -------------------------------------------------------------------------
    // DOORSTEP VISIT: Ask for Client Doorstep Address
    // -------------------------------------------------------------------------
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppTheme.border.withValues(alpha: 0.8),
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Doorstep Delivery Address',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  SizedBox(height: 1),
                  Text(
                    'Artist Anusha will arrive at this address',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w400,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              if (user != null)
                GestureDetector(
                  onTap: () =>
                      setState(() => _isEditingDetails = !_isEditingDetails),
                  child: Text(
                    _isEditingDetails ? 'Done' : 'Edit',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.primary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),

          // If Logged in and not in edit mode: Clean summarized card
          if (user != null && !_isEditingDetails) ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAF9),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.border, width: 0.6),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.person_outline,
                        size: 14,
                        color: AppTheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _nameController.text.isNotEmpty
                            ? _nameController.text
                            : user.name,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '(${_phoneController.text.isNotEmpty ? _phoneController.text : user.phone})',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w400,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 14,
                        color: AppTheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _addressController.text.isNotEmpty
                              ? _addressController.text
                              : (user.address ?? 'Bahadurpally, Hyderabad'),
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w400,
                            color: AppTheme.textSecondary,
                            height: 1.25,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ] else ...[
            // Editable Inputs
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Your Full Name',
                labelStyle: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textSecondary,
                ),
                prefixIcon: const Icon(Icons.person_outline, size: 16),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              decoration: InputDecoration(
                labelText: '10-digit Phone Number',
                labelStyle: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textSecondary,
                ),
                prefixIcon: const Icon(Icons.phone_outlined, size: 16),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _addressController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText:
                    'Your Doorstep Address (House/Flat, Street, Landmark)',
                labelStyle: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textSecondary,
                ),
                prefixIcon: const Icon(Icons.location_on_outlined, size: 16),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],

          const SizedBox(height: 8),

          // Optional Special Requests
          TextFormField(
            controller: _notesController,
            decoration: InputDecoration(
              hintText: 'Special Requests / Landmark / Timing Notes (optional)',
              hintStyle: const TextStyle(
                fontSize: 11,
                color: AppTheme.textMuted,
              ),
              prefixIcon: const Icon(Icons.edit_note_outlined, size: 18),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 8,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppTheme.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppTheme.border),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 5. BILL SUMMARY (Minimal, Transparent)
  // ===========================================================================
  Widget _buildBillSummary() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppTheme.border.withValues(alpha: 0.8),
          width: 0.8,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Service Fee',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: AppTheme.textSecondary,
                ),
              ),
              Text(
                '₹${_selectedService.price}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _isDoorstep
                    ? 'Doorstep Travel & Sanitized Kit'
                    : 'Studio Visit Appointment',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: AppTheme.textSecondary,
                ),
              ),
              const Text(
                'FREE',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.success,
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(color: AppTheme.border, height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Payable',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
              ),
              Text(
                '₹${_selectedService.price}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.primary,
                  fontFamily: 'serif',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BookingSuccessBlastDialog extends StatefulWidget {
  final String bookingId;
  final String serviceTitle;
  final String dateFormatted;
  final String selectedSlot;
  final VoidCallback onDone;

  const _BookingSuccessBlastDialog({
    required this.bookingId,
    required this.serviceTitle,
    required this.dateFormatted,
    required this.selectedSlot,
    required this.onDone,
  });

  @override
  State<_BookingSuccessBlastDialog> createState() =>
      _BookingSuccessBlastDialogState();
}

class _BookingSuccessBlastDialogState extends State<_BookingSuccessBlastDialog>
    with TickerProviderStateMixin {
  late final AnimationController _cardController;
  late final AnimationController _blastController;
  late final Animation<double> _cardScale;
  late final Animation<double> _cardOpacity;
  late final List<_BlastParticle> _particles;

  @override
  void initState() {
    super.initState();
    _cardController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _cardScale = CurvedAnimation(
      parent: _cardController,
      curve: Curves.easeOutBack,
    );
    _cardOpacity = CurvedAnimation(
      parent: _cardController,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    );

    _blastController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    final rng = math.Random(42);
    const palette = [
      AppTheme.primary,
      AppTheme.goldAccent,
      AppTheme.success,
      Color(0xFFE91E63),
      Color(0xFFFF9800),
      Color(0xFF9C27B0),
    ];

    _particles = List.generate(56, (i) {
      final angle = (i / 56) * math.pi * 2 + (rng.nextDouble() - 0.5) * 0.28;
      final speed = 130.0 + rng.nextDouble() * 230.0;
      return _BlastParticle(
        angle: angle,
        speed: speed,
        size: 5.0 + rng.nextDouble() * 6.0,
        rotationSpeed: (rng.nextDouble() - 0.5) * 10.0,
        color: palette[i % palette.length],
        isCircle: i % 3 == 0,
      );
    });

    _cardController.forward();
    _blastController.forward();
  }

  @override
  void dispose() {
    _cardController.dispose();
    _blastController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Full-screen radial confetti & shockwave blast
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _blastController,
              builder: (context, _) {
                return CustomPaint(
                  painter: _ConfettiBlastPainter(
                    progress: _blastController.value,
                    particles: _particles,
                  ),
                );
              },
            ),
          ),
        ),

        // Pop-in Booking Success Dialog
        FadeTransition(
          opacity: _cardOpacity,
          child: ScaleTransition(
            scale: _cardScale,
            child: AlertDialog(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: Row(
                children: [
                  ScaleTransition(
                    scale: _cardScale,
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: const BoxDecoration(
                        color: AppTheme.successLight,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check,
                        color: AppTheme.success,
                        size: 22,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Booking Successful!',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                        fontFamily: 'serif',
                      ),
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryLight,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'ID: ${widget.bookingId}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Your booking for "${widget.serviceTitle}" on ${widget.dateFormatted} at ${widget.selectedSlot} has been placed successfully.',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w400,
                      color: AppTheme.textSecondary,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.successLight,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppTheme.success.withValues(alpha: 0.3),
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.event_available_outlined,
                          size: 16,
                          color: AppTheme.success,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Your appointment is saved. You can track or manage it anytime in My Bookings.',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                              color: AppTheme.success,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              actions: [
                ElevatedButton(
                  onPressed: widget.onDone,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                  ),
                  child: const Text(
                    'Back to Services',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BlastParticle {
  final double angle;
  final double speed;
  final double size;
  final double rotationSpeed;
  final Color color;
  final bool isCircle;

  const _BlastParticle({
    required this.angle,
    required this.speed,
    required this.size,
    required this.rotationSpeed,
    required this.color,
    required this.isCircle,
  });
}

class _ConfettiBlastPainter extends CustomPainter {
  final double progress;
  final List<_BlastParticle> particles;

  _ConfettiBlastPainter({
    required this.progress,
    required this.particles,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;

    final center = Offset(size.width / 2, size.height / 2);

    // Expanding shockwave ring
    if (progress < 0.45) {
      final ringT = progress / 0.45;
      final ringPaint = Paint()
        ..color = AppTheme.goldAccent.withValues(alpha: (1 - ringT) * 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0 * (1 - ringT) + 1.0;
      canvas.drawCircle(center, 40 + ringT * 190, ringPaint);
    }

    // Radial confetti burst with gentle gravity & fade
    final eased = Curves.easeOutCubic.transform(progress);
    final fade = progress > 0.65 ? 1.0 - ((progress - 0.65) / 0.35) : 1.0;

    for (final p in particles) {
      final distance = p.speed * eased;
      final gravityY = 140.0 * progress * progress;
      final dx = center.dx + math.cos(p.angle) * distance;
      final dy = center.dy + math.sin(p.angle) * distance + gravityY;

      final paint = Paint()
        ..color = p.color.withValues(alpha: fade.clamp(0.0, 1.0));

      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(p.rotationSpeed * progress);

      if (p.isCircle) {
        canvas.drawCircle(Offset.zero, p.size * 0.45, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size,
              height: p.size * 0.55,
            ),
            const Radius.circular(1.5),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiBlastPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
