import 'package:flutter/material.dart';
import '../models/booking_item.dart';
import '../data/services_data.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'catalog_screen.dart';
import 'my_bookings_screen.dart';
import 'profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  final List<BookingItem> _bookings = List.from(kInitialBookings);

  void _onBookingCreated(BookingItem booking) {
    setState(() {
      _bookings.insert(0, booking);
      _currentIndex = 2; // Switch to Appointments tab
    });
  }

  void _handleTabChange(int index) {
    setState(() => _currentIndex = index);
  }

  void _onBottomNavTapped(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AuthService.instance,
      builder: (context, _) {
        final screens = [
          HomeScreen(
            onTabChange: _handleTabChange,
            onBookingCreated: _onBookingCreated,
          ),
          CatalogScreen(onBookingCreated: _onBookingCreated),
          MyBookingsScreen(
            bookings: _bookings,
            onBookNewTap: () => _handleTabChange(1),
          ),
          ProfileScreen(
            bookings: _bookings,
            onViewBookingsTap: () => _handleTabChange(2),
            onBookNewTap: () => _handleTabChange(1),
            onLoggedOut: () => setState(() => _currentIndex = 0),
          ),
        ];

        return Scaffold(
          body: IndexedStack(index: _currentIndex, children: screens),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: AppTheme.border, width: 0.8),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Center(
                heightFactor: 1.0,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: BottomNavigationBar(
                    currentIndex: _currentIndex,
                    onTap: _onBottomNavTapped,
                    type: BottomNavigationBarType.fixed,
                    backgroundColor: Colors.white,
                    elevation: 0,
                    selectedItemColor: AppTheme.primary,
                    unselectedItemColor: AppTheme.textMuted,
                    selectedLabelStyle: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                    unselectedLabelStyle: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                    ),
                    items: const [
                      BottomNavigationBarItem(
                        icon: Icon(Icons.home_outlined),
                        activeIcon: Icon(Icons.home),
                        label: 'Home',
                      ),
                      BottomNavigationBarItem(
                        icon: Icon(Icons.spa_outlined),
                        activeIcon: Icon(Icons.spa),
                        label: 'Services',
                      ),
                      BottomNavigationBarItem(
                        icon: Icon(Icons.calendar_today_outlined),
                        activeIcon: Icon(Icons.calendar_today),
                        label: 'Bookings',
                      ),
                      BottomNavigationBarItem(
                        icon: Icon(Icons.menu_rounded),
                        activeIcon: Icon(Icons.menu_rounded),
                        label: 'Menu',
                      ),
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
}
