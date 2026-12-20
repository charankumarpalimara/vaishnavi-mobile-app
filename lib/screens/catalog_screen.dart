import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/service_item.dart';
import '../models/booking_item.dart';
import '../providers/services_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/service_card.dart';
import '../widgets/category_pill.dart';
import 'service_detail_modal.dart';
import 'booking_screen.dart';
import 'login_screen.dart';
import '../services/auth_service.dart';
import '../widgets/beauty_loader.dart';
import '../widgets/offline_placeholder.dart';
import '../providers/connectivity_provider.dart';

class CatalogScreen extends ConsumerStatefulWidget {
  final Function(BookingItem)? onBookingCreated;

  const CatalogScreen({
    super.key,
    this.onBookingCreated,
  });

  @override
  ConsumerState<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends ConsumerState<CatalogScreen> {
  String _selectedCategory = 'all';
  String _searchQuery = '';
  final _searchController = TextEditingController();
  late final ScrollController _scrollController;
  Timer? _searchDebounce;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    if (currentScroll >= maxScroll - 160) {
      final currentLimit = ref.read(servicesLimitProvider);
      final categoryServices =
          ref.read(
            asyncCatalogServicesProvider((
              categoryId: _selectedCategory,
              search: _searchQuery,
            )),
          ).value ??
          const <ServiceItem>[];

      if (!_isLoadingMore && categoryServices.length >= currentLimit) {
        setState(() => _isLoadingMore = true);
        ref.read(servicesLimitProvider.notifier).state = currentLimit + 10;
        Future.delayed(const Duration(milliseconds: 600), () {
          if (mounted) setState(() => _isLoadingMore = false);
        });
      }
    }
  }

  Future<void> _handleRefresh() async {
    _isLoadingMore = false;
    ref.read(servicesLimitProvider.notifier).state = 10;
    ref.invalidate(
      asyncCatalogServicesProvider((
        categoryId: _selectedCategory,
        search: _searchQuery,
      )),
    );
    ref.invalidate(asyncCategoriesProvider);
    await Future.delayed(const Duration(milliseconds: 700));
  }

  void _onSearchChanged(String val) {
    final trimmed = val.trim();
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted || trimmed == _searchQuery) return;
      setState(() {
        _searchQuery = trimmed;
        _isLoadingMore = false;
      });
      ref.read(servicesLimitProvider.notifier).state = 10;
    });
  }

  void _applySearchImmediately(String val) {
    _searchDebounce?.cancel();
    final trimmed = val.trim();
    setState(() {
      _searchQuery = trimmed;
      _isLoadingMore = false;
    });
    ref.read(servicesLimitProvider.notifier).state = 10;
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
  void dispose() {
    _searchDebounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asyncServices = ref.watch(
      asyncCatalogServicesProvider((
        categoryId: _selectedCategory,
        search: _searchQuery,
      )),
    );
    final services = asyncServices.value ?? const <ServiceItem>[];
    final isInitialLoading =
        asyncServices.isLoading && !_isLoadingMore && !asyncServices.hasValue;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        title: const Text('Services & Pricing'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Column(
            children: [
          // Search Box
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              onSubmitted: _applySearchImmediately,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search saree draping, bridal makeup, facial...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _searchController,
                  builder: (context, value, child) {
                    if (value.text.isEmpty) return const SizedBox.shrink();
                    return IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        _applySearchImmediately('');
                      },
                    );
                  },
                ),
              ),
            ),
          ),

          // Categories Horizontal Filter
          Builder(
            builder: (context) {
              final categories = ref.watch(categoriesProvider);
              if (categories.isEmpty) return const SizedBox.shrink();
              return SizedBox(
                height: 98,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: categories.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 10),
                  itemBuilder: (ctx, idx) {
                    final cat = categories[idx];
                    return CategoryPill(
                      category: cat,
                      isSelected: _selectedCategory == cat.id,
                      onTap: () {
                        setState(() {
                          _selectedCategory = cat.id;
                          _isLoadingMore = false;
                        });
                        ref.read(servicesLimitProvider.notifier).state = 10;
                        if (_scrollController.hasClients) {
                          _scrollController.jumpTo(0);
                        }
                      },
                    );
                  },
                ),
              );
            },
          ),

          const SizedBox(height: 8),

          // Total Count Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${services.length} services available',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppTheme.textSecondary,
                  ),
                ),
                if (_selectedCategory != 'all' || _searchQuery.isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      _searchController.clear();
                      setState(() {
                        _selectedCategory = 'all';
                        _searchQuery = '';
                      });
                    },
                    child: const Text(
                      'Reset Filters',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Services List
          Expanded(
            child: BeautyRefreshIndicator(
              onRefresh: _handleRefresh,
              refreshMessage: 'Updating salon services & prices...',
              child: isInitialLoading
                  ? const Center(
                      child: BeautyLoader(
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
                  : (asyncServices.hasError && services.isEmpty)
                  ? (ref.watch(isOfflineProvider)
                        ? OfflinePlaceholder(
                            onRetry: () {
                              ref.invalidate(asyncCategoriesProvider);
                              ref.invalidate(
                                asyncCatalogServicesProvider((
                                  categoryId: _selectedCategory,
                                  search: _searchQuery,
                                )),
                              );
                            },
                          )
                        : SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 48,
                                horizontal: 24,
                              ),
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.cloud_off_rounded,
                                      size: 48,
                                      color: AppTheme.textMuted,
                                    ),
                                    const SizedBox(height: 12),
                                    const Text(
                                      'Unable to load services',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w500,
                                        color: AppTheme.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      asyncServices.error
                                          .toString()
                                          .replaceFirst('Exception: ', ''),
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w400,
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    ElevatedButton.icon(
                                      onPressed: () {
                                        ref.invalidate(asyncCategoriesProvider);
                                        ref.invalidate(
                                          asyncCatalogServicesProvider((
                                            categoryId: _selectedCategory,
                                            search: _searchQuery,
                                          )),
                                        );
                                      },
                                      icon: const Icon(Icons.refresh, size: 16),
                                      label: const Text('Retry'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ))
                  : services.isEmpty
                  ? (ref.watch(isOfflineProvider)
                      ? OfflinePlaceholder(
                          onRetry: () {
                            ref.invalidate(asyncCategoriesProvider);
                            ref.invalidate(
                              asyncCatalogServicesProvider((
                                categoryId: _selectedCategory,
                                search: _searchQuery,
                              )),
                            );
                          },
                        )
                      : SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 40),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.search_off,
                                      size: 48, color: AppTheme.textMuted),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'No services found',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Try searching for another term or clear filters.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  OutlinedButton(
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() {
                                        _selectedCategory = 'all';
                                        _searchQuery = '';
                                      });
                                    },
                                    child: const Text('View All Services'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ))
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final isTablet = constraints.maxWidth >= 680;
                        if (isTablet) {
                          final crossAxisCount =
                              constraints.maxWidth >= 1050 ? 3 : 2;
                          return GridView.builder(
                            controller: _scrollController,
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.all(16),
                            itemCount: services.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              crossAxisSpacing: 14,
                              mainAxisSpacing: 14,
                              mainAxisExtent: 248,
                            ),
                            itemBuilder: (ctx, idx) {
                              final svc = services[idx];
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
                          controller: _scrollController,
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                          itemCount: services.length + (_isLoadingMore ? 1 : 0),
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (ctx, idx) {
                            if (idx == services.length) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                child: Center(
                                  child: BeautyLoader.compact(
                                    size: 24,
                                    message: 'Loading more services...',
                                  ),
                                ),
                              );
                            }
                            final svc = services[idx];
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
            ),
          ),
        ],
      ),
    ),
  ),
);
  }
}

