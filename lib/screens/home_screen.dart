import 'dart:async';
import 'package:flutter/material.dart';
import '../data/services_data.dart';
import '../models/service_item.dart';
import '../models/booking_item.dart';
import '../theme/app_theme.dart';
import '../widgets/service_card.dart';
import '../widgets/category_pill.dart';
import '../services/url_service.dart';
import 'service_detail_modal.dart';
import 'booking_screen.dart';
import 'login_screen.dart';
import '../services/auth_service.dart';
import '../widgets/beauty_loader.dart';

class HomeScreen extends StatefulWidget {
  final Function(int) onTabChange;
  final Function(BookingItem) onBookingCreated;

  const HomeScreen({
    super.key,
    required this.onTabChange,
    required this.onBookingCreated,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedCategory = 'all';
  late final PageController _bannerController;
  int _currentBannerIndex = 0;
  Timer? _bannerTimer;

  final List<Map<String, dynamic>> _heroBanners = [
    {
      'image': 'assets/images/hero_glow_offer.png',
      'badge': '✨ Doorstep & Studio Bridal',
      'title': 'Muhurtham Bridal &\nHD Makeup Elegance',
      'subtitle': 'Certified specialist Anusha • Box pleats & poola jada',
      'primaryCta': 'Explore Bridal',
      'category': 'saree-draping',
    },
    {
      'image': 'assets/images/hero_spa_relax.png',
      'badge': '🌿 Luxury Home Spa & Glow',
      'title': '24K Gold Facials &\nOrganic Herbals',
      'subtitle': 'Shahnaz Husain Gold, O3+ Cleanups & Massage',
      'primaryCta': 'View Facials',
      'category': 'facials',
    },
  ];

  @override
  void initState() {
    super.initState();
    _bannerController = PageController();
    _startBannerTimer();
  }

  void _startBannerTimer() {
    _bannerTimer?.cancel();
    _bannerTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (!mounted) return;
      final nextIndex = (_currentBannerIndex + 1) % _heroBanners.length;
      _bannerController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerController.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    await Future.delayed(const Duration(milliseconds: 700));
    if (mounted) {
      setState(() {
        _currentBannerIndex = 0;
      });
    }
  }

  List<ServiceItem> get _filteredServices {
    if (_selectedCategory == 'all') {
      return kServices.take(6).toList();
    }
    return kServices.where((s) => s.categoryId == _selectedCategory).toList();
  }

  void _navigateToBooking(ServiceItem service) {
    if (AuthService.instance.isLoggedIn) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BookingScreen(
            initialService: service,
            onBookingCreated: widget.onBookingCreated,
          ),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => LoginScreen(
            onLoginSuccess: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BookingScreen(
                    initialService: service,
                    onBookingCreated: widget.onBookingCreated,
                  ),
                ),
              );
            },
            onBrowseAsGuest: () => Navigator.pop(context),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AuthService.instance,
      builder: (context, _) {
        final user = AuthService.instance.currentUser;
        final userName = (user != null && user.name.trim().isNotEmpty)
            ? user.name.trim()
            : 'Guest User';
        final userLocation = (user != null &&
                user.address != null &&
                user.address!.trim().isNotEmpty)
            ? user.address!.trim()
            : 'Bahadurpally & Within 15 KM';
        final initial = (user != null && user.name.trim().isNotEmpty)
            ? user.name.trim().substring(0, 1).toUpperCase()
            : null;

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            title: InkWell(
              onTap: () => widget.onTabChange(3),
              borderRadius: BorderRadius.circular(8),
              child: Row(
                children: [
                  // User Avatar / Initial Circle
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.primaryLight,
                      border: Border.all(
                        color: AppTheme.primary.withValues(alpha: 0.25),
                        width: 1.5,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: initial != null
                        ? Text(
                            initial,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.primary,
                              fontFamily: 'serif',
                            ),
                          )
                        : const Icon(
                            Icons.person_outline,
                            size: 20,
                            color: AppTheme.primary,
                          ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                userName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  color: AppTheme.textPrimary,
                                  fontFamily: 'serif',
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ),
                            if (user != null) ...[
                              const SizedBox(width: 5),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.successLight,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.check_circle,
                                      size: 8,
                                      color: AppTheme.success,
                                    ),
                                    SizedBox(width: 2.5),
                                    Text(
                                      'Verified',
                                      style: TextStyle(
                                        fontSize: 8.5,
                                        fontWeight: FontWeight.w500,
                                        color: AppTheme.success,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              size: 10,
                              color: AppTheme.textMuted,
                            ),
                            const SizedBox(width: 2),
                            Expanded(
                              child: Text(
                                userLocation,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w400,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                onPressed: () => UrlService.callPhone(BusinessInfo.phone1),
                icon: const Icon(Icons.phone_outlined, color: AppTheme.primary),
                tooltip: 'Call Anusha',
              ),
              IconButton(
                onPressed: () => UrlService.openWhatsApp(),
                icon: const Icon(
                  Icons.chat_bubble_outline,
                  color: Color(0xFF25D366),
                ),
                tooltip: 'WhatsApp Chat',
              ),
            ],
          ),
          body: BeautyRefreshIndicator(
            onRefresh: _handleRefresh,
            refreshMessage: 'Refreshing services & offers...',
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                // Dual Hero Carousel (Bridal Elegance + Facial Spa)
                _buildHeroCarousel(),

                // Emergency Muhurtham Alert
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppTheme.goldAccent.withValues(alpha: 0.6),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.goldAccent.withValues(alpha: 0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.access_time_filled,
                        color: Color(0xFF8A6517),
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Early Morning Muhurtham Visits Available (4:00 AM)',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF8A6517),
                              ),
                            ),
                            Text(
                              'Emergency bridal bookings accepted. Call ${BusinessInfo.phone1} directly.',
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w400,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Categories Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Service Categories',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textPrimary,
                          fontFamily: 'serif',
                        ),
                      ),
                      TextButton(
                        onPressed: () => widget.onTabChange(1),
                        child: const Text(
                          'View All →',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Horizontal Categories Scroll
                SizedBox(
                  height: 98,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: kCategories.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 10),
                    itemBuilder: (ctx, idx) {
                      final cat = kCategories[idx];
                      return CategoryPill(
                        category: cat,
                        isSelected: _selectedCategory == cat.id,
                        onTap: () => setState(() => _selectedCategory = cat.id),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 20),

                // Featured Services Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Featured Services',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textPrimary,
                          fontFamily: 'serif',
                        ),
                      ),
                      Text(
                        '${_filteredServices.length} items',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Services List (Responsive Grid on Tablet, List on Phone)
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isTablet = constraints.maxWidth >= 680;
                    if (isTablet) {
                      final crossAxisCount = constraints.maxWidth >= 1050
                          ? 3
                          : 2;
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _filteredServices.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          mainAxisExtent: 248,
                        ),
                        itemBuilder: (ctx, idx) {
                          final svc = _filteredServices[idx];
                          return ServiceCard(
                            service: svc,
                            onBookTap: () => _navigateToBooking(svc),
                            onDetailsTap: () => ServiceDetailModal.show(
                              context,
                              svc,
                              () => _navigateToBooking(svc),
                            ),
                          );
                        },
                      );
                    }
                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _filteredServices.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (ctx, idx) {
                        final svc = _filteredServices[idx];
                        return ServiceCard(
                          service: svc,
                          onBookTap: () => _navigateToBooking(svc),
                          onDetailsTap: () => ServiceDetailModal.show(
                            context,
                            svc,
                            () => _navigateToBooking(svc),
                          ),
                        );
                      },
                    );
                  },
                ),

                const SizedBox(height: 24),

                // Why Choose Vaishnavi Card
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Why Choose Vaishnavi Beauty?',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textPrimary,
                          fontFamily: 'serif',
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildTrustPoint(
                        icon: Icons.verified_user_outlined,
                        title: '100% Genuine Branded Cosmetics',
                        subtitle:
                            'Kryolan, PAC, MAC, Shahnaz Husain, O3+ products.',
                      ),
                      const SizedBox(height: 10),
                      _buildTrustPoint(
                        icon: Icons.clean_hands_outlined,
                        title: 'High Hygiene & Single-Use Disposables',
                        subtitle:
                            'Sanitized tools, disposable wax strips and fresh towels.',
                      ),
                      const SizedBox(height: 10),
                      _buildTrustPoint(
                        icon: Icons.timer_outlined,
                        title: 'Strict Punctuality for Muhurthams',
                        subtitle:
                            'Arrives 15 mins prior for auspicious time commitments.',
                      ),
                      const SizedBox(height: 10),
                      _buildTrustPoint(
                        icon: Icons.payments_outlined,
                        title: 'Transparent Pricing, No Advance Mandate',
                        subtitle:
                            'Pay after service satisfaction via GPay, PhonePe, or Cash.',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Studio Location & Direct Contact
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Studio Location & Contact',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        BusinessInfo.address,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => UrlService.openGoogleMaps(),
                            icon: const Icon(Icons.map_outlined, size: 14),
                            label: const Text(
                              'Google Maps',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            onPressed: () =>
                                UrlService.callPhone(BusinessInfo.phone1),
                            icon: const Icon(Icons.phone, size: 14),
                            label: const Text(
                              'Call Artist',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    ),
  );
      },
    );
  }

  Widget _buildTrustPoint({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppTheme.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeroCarousel() {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isTablet = screenWidth >= 600;
    final carouselHeight = isTablet
        ? (screenWidth >= 900 ? 280.0 : 230.0)
        : 195.0;

    return Column(
      children: [
        const SizedBox(height: 12),
        SizedBox(
          height: carouselHeight,
          child: PageView.builder(
            controller: _bannerController,
            onPageChanged: (index) {
              setState(() => _currentBannerIndex = index);
            },
            itemCount: _heroBanners.length,
            itemBuilder: (context, index) {
              final banner = _heroBanners[index];
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedCategory = banner['category'] as String;
                  });
                  widget.onTabChange(1);
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(
                      banner['image'] as String,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 10),

        // Carousel Indicators
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_heroBanners.length, (index) {
            final isActive = _currentBannerIndex == index;
            return GestureDetector(
              onTap: () {
                _bannerTimer?.cancel();
                _bannerController.animateToPage(
                  index,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
                _startBannerTimer();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: isActive ? 22 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: isActive ? AppTheme.primary : AppTheme.border,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
