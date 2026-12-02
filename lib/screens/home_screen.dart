import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/services_data.dart';
import '../models/banner_item.dart';
import '../models/category_item.dart';
import '../models/home_item.dart';
import '../models/service_item.dart';
import '../models/booking_item.dart';
import '../providers/auth_provider.dart';
import '../providers/home_provider.dart';
import '../providers/navigation_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/service_card.dart';
import '../widgets/category_pill.dart';
import '../services/url_service.dart';
import 'service_detail_modal.dart';
import 'booking_screen.dart';
import 'login_screen.dart';
import '../services/auth_service.dart';
import '../widgets/beauty_loader.dart';
import '../widgets/app_network_image.dart';
import '../providers/connectivity_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  final Function(int)? onTabChange;
  final Function(BookingItem)? onBookingCreated;

  const HomeScreen({super.key, this.onTabChange, this.onBookingCreated});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final ScrollController _scrollController;
  bool _isLoadingMore = false;
  bool _isPullRefreshing = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    // Trigger when user scrolls near the bottom (within 160px)
    if (currentScroll >= maxScroll - 160) {
      final currentLimit = ref.read(homeLimitProvider);
      final asyncHome = ref.read(homeDataProvider);
      final currentCount = asyncHome.value?.services.length ?? 0;

      // Trigger limit increase if not already loading and more items likely exist
      if (!asyncHome.isLoading &&
          !_isLoadingMore &&
          currentCount >= currentLimit) {
        setState(() => _isLoadingMore = true);
        ref.read(homeLimitProvider.notifier).state = currentLimit + 10;
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    if (mounted) {
      setState(() {
        _isLoadingMore = false;
        _isPullRefreshing = true;
      });
    }
    try {
      ref.read(homeLimitProvider.notifier).state = 10;
      ref.invalidate(homeDataProvider);
      await ref.read(homeDataProvider.future);
    } catch (_) {
      // Ignore refresh error; UI handles error state
    } finally {
      if (mounted) {
        setState(() => _isPullRefreshing = false);
      }
    }
  }

  void _navigateToBooking(ServiceItem service) {
    if (AuthService.instance.isLoggedIn) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BookingScreen(
            serviceId: service.apiId,
            initialService: service,
            onBookingCreated: widget.onBookingCreated,
          ),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (loginCtx) => LoginScreen(
            onLoginSuccess: () {
              Navigator.of(loginCtx).pop();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BookingScreen(
                    serviceId: service.apiId,
                    initialService: service,
                    onBookingCreated: widget.onBookingCreated,
                  ),
                ),
              );
            },
            onBrowseAsGuest: () => Navigator.of(loginCtx).pop(),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<HomeItem>>(homeDataProvider, (_, next) {
      if (!next.isLoading && _isLoadingMore && mounted) {
        setState(() => _isLoadingMore = false);
      }
    });

    final selectedCategory = ref.watch(homeSelectedCategoryProvider);
    final asyncHome = ref.watch(homeDataProvider);
    final HomeItem? homeData = asyncHome.value;

    // Categories strictly from /api/user/home (with "All Services" pill prepended)
    final remoteCategories = homeData?.categories ?? const <CategoryItem>[];
    final categories = remoteCategories.isEmpty
        ? const <CategoryItem>[]
        : (remoteCategories.any((c) => c.id == 'all')
              ? remoteCategories
              : <CategoryItem>[
                  const CategoryItem(
                    id: 'all',
                    name: 'All Services',
                    description:
                        'Browse all salon, bridal and grooming services',
                    iconKey: 'sparkles',
                    imageUrl:
                        'https://images.unsplash.com/photo-1560066984-138dadb4c035?auto=format&fit=crop&w=400&q=80',
                  ),
                  ...remoteCategories,
                ]);

    // Services strictly from /api/user/home
    final asyncServices = asyncHome.whenData((h) => h.services);
    final displayServices = homeData?.services ?? const <ServiceItem>[];
    final isCategoriesLoading = asyncHome.isLoading && remoteCategories.isEmpty;
    final user = ref.watch(authProvider);
    final userName = (user != null && user.name.trim().isNotEmpty)
        ? user.name.trim()
        : 'Guest User';
    final userLocation =
        (user != null &&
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
          onTap: () {
            if (widget.onTabChange != null) {
              widget.onTabChange!(3);
            } else {
              ref.read(navigationProvider.notifier).navigateToProfile();
            }
          },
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
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Dual Hero Carousel (Bridal Elegance + Facial Spa)
                  _HeroBannerCarousel(
                    onBannerTap: () {
                      if (widget.onTabChange != null) {
                        widget.onTabChange!(1);
                      } else {
                        ref
                            .read(navigationProvider.notifier)
                            .navigateToServices();
                      }
                    },
                  ),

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
                          onPressed: () {
                            if (widget.onTabChange != null) {
                              widget.onTabChange!(1);
                            } else {
                              ref
                                  .read(navigationProvider.notifier)
                                  .navigateToServices();
                            }
                          },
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
                    child: isCategoriesLoading
                        ? ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: 6,
                            separatorBuilder: (context, index) =>
                                const SizedBox(width: 10),
                            itemBuilder: (ctx, idx) => _buildCategoryShimmer(),
                          )
                        : ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: categories.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(width: 10),
                            itemBuilder: (ctx, idx) {
                              final cat = categories[idx];
                              return CategoryPill(
                                category: cat,
                                isSelected: selectedCategory == cat.id,
                                onTap: () {
                                  if (_isLoadingMore) {
                                    setState(() => _isLoadingMore = false);
                                  }
                                  ref
                                      .read(
                                        homeSelectedCategoryProvider.notifier,
                                      )
                                      .state = cat
                                      .id;
                                  ref.read(homeLimitProvider.notifier).state =
                                      10;
                                },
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
                          (asyncServices.isLoading &&
                                  asyncServices.value == null)
                              ? 'Loading...'
                              : '${displayServices.length} items',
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

                  // Services List or Loading Indicator (never overlaps with load-more or pull-to-refresh)
                  if (asyncServices.isLoading &&
                      !_isLoadingMore &&
                      !_isPullRefreshing)
                    Container(
                      height: 180,
                      alignment: Alignment.center,
                      child: const BeautyLoader(
                        size: 38,
                        padding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        message: 'Loading services...',
                        subMessage:
                            'Fetching real-time salon & bridal services',
                      ),
                    )
                  else if (asyncServices.hasError &&
                      asyncServices.value == null)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 24,
                      ),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF1F2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFFECDD3)),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                ref.watch(isOfflineProvider)
                                    ? Icons.wifi_off_rounded
                                    : Icons.cloud_off_rounded,
                                size: 36,
                                color: AppTheme.error,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                ref.watch(isOfflineProvider)
                                    ? 'You are currently offline'
                                    : 'Unable to load services',
                                style: const TextStyle(
                                  color: AppTheme.error,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                ref.watch(isOfflineProvider)
                                    ? 'Please check your internet connection and try again.'
                                    : 'Please check your connection and tap retry.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton.icon(
                                onPressed: () =>
                                    ref.invalidate(homeDataProvider),
                                icon: const Icon(
                                  Icons.refresh_rounded,
                                  size: 16,
                                ),
                                label: const Text('Retry Connection'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else if (displayServices.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 32,
                      ),
                      child: Center(
                        child: Column(
                          children: [
                            const Icon(
                              Icons.spa_outlined,
                              size: 40,
                              color: AppTheme.textMuted,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'No services found in this category',
                              style: TextStyle(
                                color: AppTheme.textMuted,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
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
                            itemCount: displayServices.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: crossAxisCount,
                                  crossAxisSpacing: 14,
                                  mainAxisSpacing: 14,
                                  mainAxisExtent: 248,
                                ),
                            itemBuilder: (ctx, idx) {
                              final svc = displayServices[idx];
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
                          itemCount: displayServices.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (ctx, idx) {
                            final svc = displayServices[idx];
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

                  if (_isLoadingMore &&
                      !_isPullRefreshing &&
                      asyncServices.isLoading &&
                      displayServices.isNotEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: BeautyLoader.compact(
                          size: 24,
                          message: 'Loading more services...',
                        ),
                      ),
                    ),

                  const SizedBox(height: 24),

                  // // Why Choose Vaishnavi Card
                  // Container(
                  //   margin: const EdgeInsets.symmetric(horizontal: 16),
                  //   padding: const EdgeInsets.all(16),
                  //   decoration: BoxDecoration(
                  //     color: Colors.white,
                  //     borderRadius: BorderRadius.circular(12),
                  //     border: Border.all(color: AppTheme.border),
                  //   ),
                  //   child: Column(
                  //     crossAxisAlignment: CrossAxisAlignment.start,
                  //     children: [
                  //       const Text(
                  //         'Why Choose Vaishnavi Beauty?',
                  //         style: TextStyle(
                  //           fontSize: 15,
                  //           fontWeight: FontWeight.w500,
                  //           color: AppTheme.textPrimary,
                  //           fontFamily: 'serif',
                  //         ),
                  //       ),
                  //       const SizedBox(height: 12),
                  //       _buildTrustPoint(
                  //         icon: Icons.verified_user_outlined,
                  //         title: '100% Genuine Branded Cosmetics',
                  //         subtitle:
                  //             'Kryolan, PAC, MAC, Shahnaz Husain, O3+ products.',
                  //       ),
                  //       const SizedBox(height: 10),
                  //       _buildTrustPoint(
                  //         icon: Icons.clean_hands_outlined,
                  //         title: 'High Hygiene & Single-Use Disposables',
                  //         subtitle:
                  //             'Sanitized tools, disposable wax strips and fresh towels.',
                  //       ),
                  //       const SizedBox(height: 10),
                  //       _buildTrustPoint(
                  //         icon: Icons.timer_outlined,
                  //         title: 'Strict Punctuality for Muhurthams',
                  //         subtitle:
                  //             'Arrives 15 mins prior for auspicious time commitments.',
                  //       ),
                  //       const SizedBox(height: 10),
                  //       _buildTrustPoint(
                  //         icon: Icons.payments_outlined,
                  //         title: 'Transparent Pricing, No Advance Mandate',
                  //         subtitle:
                  //             'Pay after service satisfaction via GPay, PhonePe, or Cash.',
                  //       ),
                  //     ],
                  //   ),
                  // ),
                  // const SizedBox(height: 24),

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

                  const SizedBox(height: 96),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryShimmer() {
    return SizedBox(
      width: 72,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 2),
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFF9FAFB),
              border: Border.all(color: AppTheme.border, width: 1.2),
            ),
            child: const Center(
              child: SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 1.8,
                  color: AppTheme.primaryLight,
                ),
              ),
            ),
          ),
          const SizedBox(height: 7),
          Container(
            width: 48,
            height: 9,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }
}

/// Isolated hero banner carousel so auto-scroll never rebuilds the entire HomeScreen.
class _HeroBannerCarousel extends ConsumerStatefulWidget {
  final VoidCallback onBannerTap;

  const _HeroBannerCarousel({required this.onBannerTap});

  @override
  ConsumerState<_HeroBannerCarousel> createState() =>
      _HeroBannerCarouselState();
}

class _HeroBannerCarouselState extends ConsumerState<_HeroBannerCarousel> {
  late final PageController _pageController;
  final ValueNotifier<int> _currentIndex = ValueNotifier<int>(0);
  Timer? _timer;
  int _lastCount = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  void _startTimer(int count) {
    _timer?.cancel();
    if (count <= 1) return;
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_pageController.hasClients) return;
      final nextIndex = (_currentIndex.value + 1) % count;
      _pageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    _currentIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final carouselHeight = screenWidth >= 900
        ? 280.0
        : (screenWidth >= 600 ? 230.0 : 195.0);

    final homeAsync = ref.watch(homeDataProvider);
    final banners = homeAsync.value?.banners ?? const <BannerItem>[];

    if (_lastCount != banners.length) {
      _lastCount = banners.length;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _startTimer(banners.length);
      });
    }

    if (homeAsync.isLoading && banners.isEmpty) {
      return Column(
        children: [
          const SizedBox(height: 12),
          Container(
            height: carouselHeight,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppTheme.primaryLight,
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.center,
            child: const CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(height: 12),
        ],
      );
    }

    if (banners.isEmpty) {
      return const SizedBox(height: 8);
    }

    return Column(
      children: [
        const SizedBox(height: 12),
        SizedBox(
          height: carouselHeight,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) => _currentIndex.value = index,
            itemCount: banners.length,
            itemBuilder: (context, index) {
              return _BannerSlideCard(
                banner: banners[index],
                onTap: widget.onBannerTap,
              );
            },
          ),
        ),
        if (banners.length > 1) ...[
          const SizedBox(height: 10),
          ValueListenableBuilder<int>(
            valueListenable: _currentIndex,
            builder: (context, activeIndex, _) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(banners.length, (index) {
                  final isActive = activeIndex == index;
                  return GestureDetector(
                    onTap: () {
                      _timer?.cancel();
                      _pageController.animateToPage(
                        index,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                      _startTimer(banners.length);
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
              );
            },
          ),
        ],
        const SizedBox(height: 12),
      ],
    );
  }
}

class _BannerSlideCard extends StatelessWidget {
  final BannerItem banner;
  final VoidCallback onTap;

  const _BannerSlideCard({required this.banner, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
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
          child: banner.isAsset
              ? Image.asset(
                  banner.imageUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  gaplessPlayback: true,
                )
              : AppNetworkImage(
                  imageUrl: banner.imageUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  memCacheWidth: 900,
                  placeholder: Container(
                    color: AppTheme.primaryLight,
                    alignment: Alignment.center,
                    child: const CircularProgressIndicator(
                      color: AppTheme.primary,
                      strokeWidth: 2,
                    ),
                  ),
                  errorWidget: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppTheme.primary,
                          AppTheme.primary.withValues(alpha: 0.78),
                        ],
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
