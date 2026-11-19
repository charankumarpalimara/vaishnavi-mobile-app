import 'package:flutter/material.dart';
import '../data/services_data.dart';
import '../models/service_item.dart';
import '../models/booking_item.dart';
import '../theme/app_theme.dart';
import '../widgets/service_card.dart';
import '../widgets/category_pill.dart';
import 'service_detail_modal.dart';
import 'booking_screen.dart';
import 'login_screen.dart';
import '../services/auth_service.dart';
import '../widgets/beauty_loader.dart';

class CatalogScreen extends StatefulWidget {
  final Function(BookingItem) onBookingCreated;

  const CatalogScreen({
    super.key,
    required this.onBookingCreated,
  });

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  String _selectedCategory = 'all';
  String _searchQuery = '';
  final _searchController = TextEditingController();

  Future<void> _handleRefresh() async {
    await Future.delayed(const Duration(milliseconds: 700));
    if (mounted) {
      setState(() {
        _searchController.clear();
        _searchQuery = '';
      });
    }
  }

  List<ServiceItem> get _filteredServices {
    return kServices.where((s) {
      final matchesCategory =
          _selectedCategory == 'all' || s.categoryId == _selectedCategory;
      final matchesSearch = _searchQuery.isEmpty ||
          s.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          s.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          s.categoryName.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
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
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final services = _filteredServices;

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
              onChanged: (val) => setState(() => _searchQuery = val.trim()),
              decoration: InputDecoration(
                hintText: 'Search saree draping, bridal makeup, facial...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
              ),
            ),
          ),

          // Categories Horizontal Filter
          SizedBox(
            height: 98,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: kCategories.length,
              separatorBuilder: (context, index) => const SizedBox(width: 10),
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
              child: services.isEmpty
                  ? SingleChildScrollView(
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
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final isTablet = constraints.maxWidth >= 680;
                        if (isTablet) {
                          final crossAxisCount =
                              constraints.maxWidth >= 1050 ? 3 : 2;
                          return GridView.builder(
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
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(16),
                          itemCount: services.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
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

