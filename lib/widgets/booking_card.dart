import 'package:flutter/material.dart';
import '../data/services_data.dart';
import '../models/booking_item.dart';
import '../services/url_service.dart';
import '../theme/app_theme.dart';

class BookingCard extends StatelessWidget {
  final BookingItem booking;

  const BookingCard({super.key, required this.booking});

  Color _getStatusBg() {
    switch (booking.status) {
      case BookingStatus.confirmed:
        return AppTheme.successLight;
      case BookingStatus.pending:
        return AppTheme.warningLight;
      case BookingStatus.completed:
        return const Color(0xFFEFF6FF); // Blue-50
      case BookingStatus.cancelled:
        return AppTheme.errorLight;
    }
  }

  Color _getStatusTextColor() {
    switch (booking.status) {
      case BookingStatus.confirmed:
        return AppTheme.success;
      case BookingStatus.pending:
        return AppTheme.warning;
      case BookingStatus.completed:
        return const Color(0xFF1D4ED8); // Blue-700
      case BookingStatus.cancelled:
        return AppTheme.error;
    }
  }

  String _getStatusText() {
    switch (booking.status) {
      case BookingStatus.confirmed:
        return 'Confirmed Slot';
      case BookingStatus.pending:
        return 'Pending Confirmation';
      case BookingStatus.completed:
        return 'Completed';
      case BookingStatus.cancelled:
        return 'Cancelled';
    }
  }

  IconData _getStatusIcon() {
    switch (booking.status) {
      case BookingStatus.confirmed:
        return Icons.check_circle_outline;
      case BookingStatus.pending:
        return Icons.access_time_rounded;
      case BookingStatus.completed:
        return Icons.task_alt;
      case BookingStatus.cancelled:
        return Icons.cancel_outlined;
    }
  }

  String get _primaryServiceTitle {
    return booking.services.isNotEmpty
        ? booking.services.first.title
        : 'Beauty Service';
  }

  String? get _serviceImageUrl {
    if (booking.services.isNotEmpty &&
        booking.services.first.imageUrl != null) {
      return booking.services.first.imageUrl;
    }
    final title = _primaryServiceTitle;
    try {
      final match = kServices.firstWhere(
        (s) => s.title.toLowerCase().trim() == title.toLowerCase().trim(),
      );
      return match.imageUrl;
    } catch (_) {
      try {
        final match = kServices.firstWhere(
          (s) =>
              title.toLowerCase().contains(s.title.toLowerCase()) ||
              s.title.toLowerCase().contains(title.toLowerCase()),
        );
        return match.imageUrl;
      } catch (_) {
        return null;
      }
    }
  }

  Widget _buildFallbackThumbnail(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppTheme.primaryLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(
        Icons.spa_outlined,
        color: AppTheme.primary,
        size: size * 0.45,
      ),
    );
  }

  void _showBookingDetailsModal(BuildContext context) {
    final isHomeVisit = booking.serviceType == ServiceDeliveryType.homeVisit;
    final primaryService = _primaryServiceTitle;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: _serviceImageUrl != null &&
                              _serviceImageUrl!.isNotEmpty
                          ? Image.network(
                              _serviceImageUrl!,
                              width: 56,
                              height: 56,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  _buildFallbackThumbnail(56),
                            )
                          : _buildFallbackThumbnail(56),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            primaryService,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w500,
                              fontFamily: 'serif',
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Booking ID: #${booking.id}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3.5,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusBg(),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        _getStatusText(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: _getStatusTextColor(),
                        ),
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Divider(color: Color(0xFFF0EDE9), height: 1),
                ),
                _buildDetailRow(
                  Icons.event_available_outlined,
                  'Appointment Schedule',
                  '${booking.date} (${booking.timeSlot})',
                ),
                const SizedBox(height: 12),
                _buildDetailRow(
                  isHomeVisit ? Icons.home_outlined : Icons.storefront_outlined,
                  'Service Type',
                  isHomeVisit
                      ? 'Doorstep Home Visit (Bahadurpally & Hyderabad)'
                      : 'Salon Studio Visit (${BusinessInfo.address})',
                ),
                const SizedBox(height: 12),
                _buildDetailRow(
                  Icons.location_on_outlined,
                  'Location Address',
                  booking.address,
                ),
                if (booking.notes != null &&
                    booking.notes!.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _buildDetailRow(
                    Icons.edit_note_outlined,
                    'Client Preferences & Styling Notes',
                    booking.notes!,
                  ),
                ],
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFAF9F8),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFF0ECE8),
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Amount Payable',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            '100% Pay after service • UPI / Cash',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                              color: AppTheme.success,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '₹${booking.totalAmount}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.primary,
                          fontFamily: 'serif',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            UrlService.callPhone(BusinessInfo.phone1),
                        icon: const Icon(Icons.phone_outlined, size: 15),
                        label: const Text(
                          'Call Artist',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          side: const BorderSide(
                            color: Color(0xFFE2DDD8),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => UrlService.openWhatsApp(
                          message:
                              'Hello Anusha, I am checking my booking #${booking.id} for "$primaryService" on ${booking.date} (${booking.timeSlot}).',
                        ),
                        icon: const Icon(Icons.chat_bubble_outline, size: 15),
                        label: const Text(
                          'WhatsApp',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF25D366),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: AppTheme.primaryLight,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, size: 14, color: AppTheme.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w400,
                  color: AppTheme.textPrimary,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isHomeVisit = booking.serviceType == ServiceDeliveryType.homeVisit;
    final primaryService = _primaryServiceTitle;
    final additionalCount = booking.services.length - 1;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFF0EDE9),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
            spreadRadius: 0,
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 1),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showBookingDetailsModal(context),
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. TOP HEADER: Delivery Mode Pill & Status Pill
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryLight,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: AppTheme.primary.withValues(alpha: 0.2),
                          width: 0.7,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isHomeVisit
                                ? Icons.home_outlined
                                : Icons.storefront_outlined,
                            size: 13,
                            color: AppTheme.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isHomeVisit ? 'Doorstep Visit' : 'Studio Visit',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3.5,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusBg(),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: _getStatusTextColor().withValues(alpha: 0.2),
                          width: 0.7,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _getStatusIcon(),
                            size: 12,
                            color: _getStatusTextColor(),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _getStatusText(),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: _getStatusTextColor(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // 2. SERVICE SPOTLIGHT: Photo Thumbnail + Service Title & Price
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: _serviceImageUrl != null &&
                              _serviceImageUrl!.isNotEmpty
                          ? Image.network(
                              _serviceImageUrl!,
                              width: 66,
                              height: 66,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  _buildFallbackThumbnail(66),
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return Container(
                                  width: 66,
                                  height: 66,
                                  color: AppTheme.primaryLight,
                                  alignment: Alignment.center,
                                  child: const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppTheme.primary,
                                    ),
                                  ),
                                );
                              },
                            )
                          : _buildFallbackThumbnail(66),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            primaryService,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.textPrimary,
                              height: 1.3,
                            ),
                          ),
                          if (additionalCount > 0) ...[
                            const SizedBox(height: 2),
                            Text(
                              '+ $additionalCount more services included',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w400,
                                color: AppTheme.primary,
                              ),
                            ),
                          ],
                          const SizedBox(height: 6),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                '₹${booking.totalAmount}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: AppTheme.primary,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                '• Pay after service',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w400,
                                  color: AppTheme.success,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // 3. HIGHLIGHTED APPOINTMENT SCHEDULE & LOCATION TICKET
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryLight.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.primary.withValues(alpha: 0.22),
                      width: 0.9,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Schedule: Date & Time (Prominently Highlighted)
                      Row(
                        children: [
                          const Icon(
                            Icons.event_available_outlined,
                            size: 15,
                            color: AppTheme.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            booking.date,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.primary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '•',
                            style: TextStyle(
                              color: AppTheme.primary.withValues(alpha: 0.5),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.schedule_outlined,
                            size: 14,
                            color: AppTheme.primary,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              booking.timeSlot,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 6),

                      // Location / Doorstep Address
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 14,
                            color: AppTheme.textSecondary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              booking.address,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w400,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),

                      // Client notes (if any)
                      if (booking.notes != null &&
                          booking.notes!.trim().isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.edit_note_rounded,
                              size: 15,
                              color: Color(0xFFB45309),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                booking.notes!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w400,
                                  color: Color(0xFF92400E),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // 4. FOOTER: Booking ID + Action Buttons
                Row(
                  children: [
                    Text(
                      '#${booking.id}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textMuted,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const Spacer(),
                    // Call Artist Button
                    OutlinedButton.icon(
                      onPressed: () =>
                          UrlService.callPhone(BusinessInfo.phone1),
                      icon: const Icon(
                        Icons.phone_outlined,
                        size: 13,
                        color: AppTheme.primary,
                      ),
                      label: const Text(
                        'Call',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.primary,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        side: BorderSide(
                          color: AppTheme.primary.withValues(alpha: 0.35),
                          width: 0.8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // WhatsApp Button
                    ElevatedButton.icon(
                      onPressed: () => UrlService.openWhatsApp(
                        message:
                            'Hello Anusha, I am checking my booking #${booking.id} for "$primaryService" on ${booking.date} (${booking.timeSlot}).',
                      ),
                      icon: const Icon(Icons.chat_bubble_outline, size: 13),
                      label: const Text(
                        'WhatsApp',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF25D366),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 6,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
