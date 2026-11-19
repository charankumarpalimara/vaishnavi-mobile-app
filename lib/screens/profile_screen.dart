import 'package:flutter/material.dart';
import '../data/services_data.dart';
import '../models/user_model.dart';
import '../models/booking_item.dart';
import '../services/auth_service.dart';
import '../services/url_service.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';
import '../widgets/beauty_loader.dart';

class ProfileScreen extends StatelessWidget {
  final List<BookingItem>? bookings;
  final VoidCallback? onViewBookingsTap;
  final VoidCallback? onBookNewTap;
  final VoidCallback? onLoggedOut;

  const ProfileScreen({
    super.key,
    this.bookings,
    this.onViewBookingsTap,
    this.onBookNewTap,
    this.onLoggedOut,
  });

  // ---------------------------------------------------------------------------
  // LUXURY SHADOW STYLES
  // ---------------------------------------------------------------------------

  static List<BoxShadow> get _cardShadow => [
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
  ];

  static List<BoxShadow> get _profileShadow => [
    BoxShadow(
      color: AppTheme.primary.withValues(alpha: 0.07),
      blurRadius: 20,
      offset: const Offset(0, 6),
      spreadRadius: 0,
    ),
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.04),
      blurRadius: 10,
      offset: const Offset(0, 2),
      spreadRadius: 0,
    ),
  ];

  static List<BoxShadow> get _tabShadow => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.06),
      blurRadius: 12,
      offset: const Offset(0, 3),
      spreadRadius: 0,
    ),
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.02),
      blurRadius: 4,
      offset: const Offset(0, 1),
      spreadRadius: 0,
    ),
  ];

  // ---------------------------------------------------------------------------
  // DIALOGS & BOTTOM SHEETS
  // ---------------------------------------------------------------------------

  void _showEditProfileDialog(BuildContext context, UserModel user) {
    final nameController = TextEditingController(text: user.name);
    final phoneController = TextEditingController(text: user.phone);
    final emailController = TextEditingController(text: user.email ?? '');
    final addressController = TextEditingController(text: user.address ?? '');
    final notesController = TextEditingController(text: user.notes ?? '');
    String? selectedPhotoUrl = user.photoUrl;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
            return Align(
              alignment: Alignment.bottomCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Container(
                  padding: EdgeInsets.only(
                    left: 20,
                    right: 20,
                    top: 20,
                    bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
                  ),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 16,
                        offset: Offset(0, -4),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Edit Profile Details',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.textPrimary,
                                fontFamily: 'serif',
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, size: 20),
                              onPressed: () => Navigator.pop(ctx),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Profile Photo Uploader Section
                        Center(
                          child: Column(
                            children: [
                              Stack(
                                alignment: Alignment.bottomRight,
                                children: [
                                  Container(
                                    width: 76,
                                    height: 76,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppTheme.primaryLight,
                                      border: Border.all(
                                        color: AppTheme.primary.withValues(
                                          alpha: 0.35,
                                        ),
                                        width: 1.8,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppTheme.primary.withValues(
                                            alpha: 0.12,
                                          ),
                                          blurRadius: 10,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    alignment: Alignment.center,
                                    child:
                                        (selectedPhotoUrl != null &&
                                            selectedPhotoUrl!.isNotEmpty)
                                        ? ClipOval(
                                            child: Image.network(
                                              selectedPhotoUrl!,
                                              width: 76,
                                              height: 76,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) =>
                                                  _buildInitialAvatar(
                                                    nameController.text,
                                                  ),
                                            ),
                                          )
                                        : _buildInitialAvatar(
                                            nameController.text,
                                          ),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      _openPhotoPickerSheet(
                                        context,
                                        selectedPhotoUrl,
                                        (newUrl) {
                                          setModalState(
                                            () => selectedPhotoUrl = newUrl,
                                          );
                                        },
                                      );
                                    },
                                    child: Container(
                                      width: 28,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        color: AppTheme.primary,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 2,
                                        ),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Colors.black26,
                                            blurRadius: 4,
                                            offset: Offset(0, 1.5),
                                          ),
                                        ],
                                      ),
                                      alignment: Alignment.center,
                                      child: const Icon(
                                        Icons.camera_alt,
                                        size: 14,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              TextButton.icon(
                                onPressed: () {
                                  _openPhotoPickerSheet(
                                    context,
                                    selectedPhotoUrl,
                                    (newUrl) {
                                      setModalState(
                                        () => selectedPhotoUrl = newUrl,
                                      );
                                    },
                                  );
                                },
                                icon: const Icon(
                                  Icons.photo_camera_outlined,
                                  size: 14,
                                  color: AppTheme.primary,
                                ),
                                label: Text(
                                  selectedPhotoUrl != null
                                      ? 'Change Profile Photo'
                                      : 'Upload Profile Photo',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: AppTheme.primary,
                                  ),
                                ),
                                style: TextButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),
                        TextField(
                          controller: nameController,
                          onChanged: (_) => setModalState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Full Name',
                            prefixIcon: Icon(Icons.person_outline, size: 18),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Mobile Number',
                            prefixIcon: Icon(Icons.phone_outlined, size: 18),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email Address',
                            prefixIcon: Icon(Icons.email_outlined, size: 18),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: addressController,
                          decoration: const InputDecoration(
                            labelText: 'Doorstep Address / Locality',
                            prefixIcon: Icon(
                              Icons.location_on_outlined,
                              size: 18,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: notesController,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Beauty & Styling Preferences',
                            hintText:
                                'e.g. Sensitive skin, box pleat drape preference',
                            prefixIcon: Icon(Icons.notes_outlined, size: 18),
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () async {
                              await AuthService.instance.updateProfile(
                                name: nameController.text.trim(),
                                phone: phoneController.text.trim(),
                                email: emailController.text.trim(),
                                address: addressController.text.trim(),
                                notes: notesController.text.trim(),
                                photoUrl: selectedPhotoUrl,
                              );
                              if (ctx.mounted) {
                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    backgroundColor: AppTheme.primary,
                                    content: Text(
                                      'Profile details saved successfully.',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                );
                              }
                            },
                            child: const Text(
                              'Save Changes',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildInitialAvatar(String name) {
    final initial = name.trim().isNotEmpty
        ? name.trim().substring(0, 1).toUpperCase()
        : 'C';
    return Text(
      initial,
      style: const TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w500,
        color: AppTheme.primary,
        fontFamily: 'serif',
      ),
    );
  }

  void _openPhotoPickerSheet(
    BuildContext context,
    String? currentUrl,
    Function(String?) onPhotoSelected,
  ) {
    final urlController = TextEditingController(text: currentUrl ?? '');
    final presetAvatars = [
      {
        'title': 'Bridal Glow',
        'url':
            'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=300&q=80',
      },
      {
        'title': 'Traditional',
        'url':
            'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=300&q=80',
      },
      {
        'title': 'Glam Salon',
        'url':
            'https://images.unsplash.com/photo-1517841905240-472988babdf9?auto=format&fit=crop&w=300&q=80',
      },
      {
        'title': 'Natural Chic',
        'url':
            'https://images.unsplash.com/photo-1508214751196-bcfd4ca60f91?auto=format&fit=crop&w=300&q=80',
      },
      {
        'title': 'Celebration',
        'url':
            'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=300&q=80',
      },
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (pickerCtx) {
        return Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Container(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(pickerCtx).viewInsets.bottom + 20,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 16,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Upload / Choose Profile Photo',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.textPrimary,
                            fontFamily: 'serif',
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 20),
                          onPressed: () => Navigator.pop(pickerCtx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Select a luxury client portrait or paste a direct web image link.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Curated Beauty Avatars',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 94,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: presetAvatars.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (ctx, idx) {
                          final item = presetAvatars[idx];
                          final url = item['url']!;
                          final isSelected = currentUrl == url;
                          return GestureDetector(
                            onTap: () {
                              onPhotoSelected(url);
                              Navigator.pop(pickerCtx);
                            },
                            child: Column(
                              children: [
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected
                                          ? AppTheme.primary
                                          : Colors.black12,
                                      width: isSelected ? 2.5 : 1,
                                    ),
                                    boxShadow: isSelected
                                        ? [
                                            BoxShadow(
                                              color: AppTheme.primary
                                                  .withValues(alpha: 0.25),
                                              blurRadius: 6,
                                              offset: const Offset(0, 2),
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: ClipOval(
                                    child: Image.network(
                                      url,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          const Icon(Icons.person, size: 30),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  item['title']!,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: isSelected
                                        ? FontWeight.w500
                                        : FontWeight.w400,
                                    color: isSelected
                                        ? AppTheme.primary
                                        : AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Or Paste Photo Web URL',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: urlController,
                            decoration: const InputDecoration(
                              hintText: 'https://example.com/photo.jpg',
                              prefixIcon: Icon(Icons.link_outlined, size: 18),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () {
                            final input = urlController.text.trim();
                            if (input.isNotEmpty) {
                              onPhotoSelected(input);
                              Navigator.pop(pickerCtx);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                          ),
                          child: const Text('Apply'),
                        ),
                      ],
                    ),
                    if (currentUrl != null && currentUrl.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            onPhotoSelected(null);
                            Navigator.pop(pickerCtx);
                          },
                          icon: const Icon(
                            Icons.delete_outline,
                            size: 16,
                            color: AppTheme.error,
                          ),
                          label: const Text(
                            'Remove Photo (Use Letter Monogram)',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.error,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: AppTheme.error.withValues(alpha: 0.3),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showAddressSheet(BuildContext context, UserModel? user) {
    final currentAddress = user?.address ?? 'Bahadurpally, Hyderabad';
    final addressController = TextEditingController(text: currentAddress);
    final popularLocalities = [
      'Bahadurpally',
      'Gandi Maisamma',
      'Bachupally',
      'Kompally',
      'Suraram',
      'Miyapur',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
            return Align(
              alignment: Alignment.bottomCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Container(
                  padding: EdgeInsets.only(
                    left: 20,
                    right: 20,
                    top: 20,
                    bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
                  ),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 16,
                        offset: Offset(0, -4),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.location_on_outlined,
                                  color: AppTheme.primary,
                                  size: 20,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Saved Doorstep Address',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: AppTheme.textPrimary,
                                    fontFamily: 'serif',
                                  ),
                                ),
                              ],
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, size: 20),
                              onPressed: () => Navigator.pop(ctx),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Vaishnavi Beauty provides doorstep salon visits in Bahadurpally and neighboring areas across Hyderabad.',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: AppTheme.textSecondary,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: addressController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText:
                                'Doorstep Address / Flat / Building / Landmark',
                            hintText:
                                'e.g. Flat 302, Sri Sai Residency, Bahadurpally, Hyderabad',
                            alignLabelWithHint: true,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Quick Area Tags:',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: popularLocalities.map((loc) {
                            return InkWell(
                              onTap: () {
                                setModalState(() {
                                  final cur = addressController.text.trim();
                                  if (cur.isEmpty) {
                                    addressController.text = '$loc, Hyderabad';
                                  } else if (!cur.contains(loc)) {
                                    addressController.text = '$cur, $loc';
                                  }
                                });
                              },
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryLight,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: AppTheme.primary.withValues(
                                      alpha: 0.2,
                                    ),
                                    width: 0.8,
                                  ),
                                ),
                                child: Text(
                                  '+ $loc',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: AppTheme.primary,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () async {
                              final newAddr = addressController.text.trim();
                              if (newAddr.isEmpty) return;

                              if (user != null) {
                                await AuthService.instance.updateProfile(
                                  name: user.name,
                                  phone: user.phone,
                                  email: user.email,
                                  address: newAddr,
                                  notes: user.notes,
                                );
                              }
                              if (ctx.mounted) {
                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    backgroundColor: AppTheme.primary,
                                    content: Text(
                                      'Doorstep address updated successfully.',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                );
                              }
                            },
                            child: const Text('Save Address'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showPaymentSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 16,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.account_balance_wallet_outlined,
                              color: AppTheme.primary,
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Payment & Transactions',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.textPrimary,
                                fontFamily: 'serif',
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 20),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Zero Advance Banner
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.successLight,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppTheme.success.withValues(alpha: 0.3),
                          width: 0.8,
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            color: AppTheme.success,
                            size: 18,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '100% Pay After Service: Zero advance payment required for regular salon visits. Pay only after you are completely satisfied!',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.success,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),
                    const Text(
                      'Accepted Payment Methods',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // UPI Option
                    _buildPaymentModeTile(
                      icon: Icons.qr_code_scanner_outlined,
                      title: 'UPI & QR Code Scanner',
                      subtitle:
                          'Google Pay, PhonePe, Paytm, BHIM UPI (UPI ID: ${BusinessInfo.upiNumber}@upi)',
                    ),
                    const SizedBox(height: 8),

                    // Cash Option
                    _buildPaymentModeTile(
                      icon: Icons.payments_outlined,
                      title: 'Cash on Delivery',
                      subtitle:
                          'Pay in cash to Lead Artist Anusha upon service completion.',
                    ),
                    const SizedBox(height: 8),

                    // Netbanking / IMPS
                    _buildPaymentModeTile(
                      icon: Icons.account_balance_outlined,
                      title: 'Net Banking & IMPS Transfer',
                      subtitle:
                          'Available for wedding & bridal package bookings.',
                    ),

                    const SizedBox(height: 16),
                    const Text(
                      'Transparent Pricing Assurance',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      '• All rates in Vaishnavi Beauty are final and inclusive of materials.\n'
                      '• Free doorstep travel within Bahadurpally locality.\n'
                      '• Itemized digital receipt provided for every appointment.',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w400,
                        color: AppTheme.textSecondary,
                        height: 1.4,
                      ),
                    ),

                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Understood'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showHygieneSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 16,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.verified_user_outlined,
                              color: AppTheme.primary,
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Hygiene & Safety Standards',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.textPrimary,
                                fontFamily: 'serif',
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 20),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _buildHygieneFeature(
                      icon: Icons.check_circle_outline,
                      title: '100% Single-Use Disposables',
                      desc:
                          'Fresh disposable bedsheets, waxing strips, tissue rolls, and wooden spatulas for every single appointment.',
                    ),
                    const SizedBox(height: 12),
                    _buildHygieneFeature(
                      icon: Icons.cleaning_services_outlined,
                      title: 'Sterilized Instruments',
                      desc:
                          'Scissors, tweezers, threading tools, and makeup brushes are thoroughly cleaned & sanitized before every visit.',
                    ),
                    const SizedBox(height: 12),
                    _buildHygieneFeature(
                      icon: Icons.star_border_outlined,
                      title: 'Premium Authenticated Brands',
                      desc:
                          'We exclusively use certified salon-grade products (Rica, L\'Oréal, O3+, Lotus, Kryolan).',
                    ),
                    const SizedBox(height: 12),
                    _buildHygieneFeature(
                      icon: Icons.shield_outlined,
                      title: 'Lead Artist Anusha (6+ Years)',
                      desc:
                          'Trained certified beautician with rigorous personal hygiene, mask protocols, and client care.',
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Close'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showAboutSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 16,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'About Vaishnavi Beauty',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.textPrimary,
                            fontFamily: 'serif',
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 20),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Vaishnavi Beauty Services is Bahadurpally\'s trusted destination for luxury doorstep salon visits and studio bridal makeovers. Founded and led by certified artist Anusha, we have served over 1,200 happy clients with a 4.94 rating.',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w400,
                        color: AppTheme.textSecondary,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Row(
                      children: [
                        Icon(
                          Icons.workspace_premium_outlined,
                          size: 16,
                          color: AppTheme.primary,
                        ),
                        SizedBox(width: 8),
                        Text(
                          '6+ Years Experience • 1,200+ Makeovers',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 16,
                          color: AppTheme.primary,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            BusinessInfo.address,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Row(
                      children: [
                        Icon(
                          Icons.access_time_outlined,
                          size: 16,
                          color: AppTheme.primary,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Open 7:00 AM – 9:00 PM (Monday – Sunday)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: UrlService.openGoogleMaps,
                            icon: const Icon(
                              Icons.directions_outlined,
                              size: 15,
                            ),
                            label: const Text('Open Maps'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () =>
                                UrlService.callPhone(BusinessInfo.phone1),
                            icon: const Icon(Icons.phone_outlined, size: 15),
                            label: const Text('Call Artist'),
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
      },
    );
  }

  void _showLogoutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Log Out',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppTheme.textPrimary,
            fontFamily: 'serif',
          ),
        ),
        content: const Text(
          'Are you sure you want to sign out from your account?',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: AppTheme.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await AuthService.instance.logout();
              onLoggedOut?.call();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: AppTheme.textPrimary,
                    content: Text(
                      'Signed out successfully.',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // BUILD METHOD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = AuthService.instance.isLoggedIn;
    final user = AuthService.instance.currentUser;
    final bookingCount = bookings?.length ?? 0;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Menu',
          style: TextStyle(
            fontSize: 18.5,
            fontWeight: FontWeight.w500,
            color: AppTheme.textPrimary,
            fontFamily: 'serif',
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => UrlService.callPhone(BusinessInfo.phone1),
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppTheme.primaryLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.phone_outlined,
                size: 17,
                color: AppTheme.primary,
              ),
            ),
            tooltip: 'Call Artist Anusha',
          ),
          IconButton(
            onPressed: UrlService.openWhatsApp,
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Color(0xFFE8F8EE),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chat_bubble_outline,
                size: 17,
                color: Color(0xFF25D366),
              ),
            ),
            tooltip: 'WhatsApp Consultation',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: BeautyRefreshIndicator(
        onRefresh: () async {
          await Future.delayed(const Duration(milliseconds: 700));
        },
        refreshMessage: 'Refreshing profile & preferences...',
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. TOP PROFILE SECTION (User Profile or Guest Card)
                  if (isLoggedIn && user != null)
                    _buildLoggedInProfileCard(context, user)
                  else
                    _buildGuestProfileCard(context),

                  const SizedBox(height: 18),

                  // 2. QUICK ACTION TABS / PILLS ROW (Bookings, Address, Transactions)
                  _buildQuickActionTabs(context, user, bookingCount),

                  const SizedBox(height: 20),

                  // 3. LUXURY HIGHLIGHT BANNER
                  _buildSignatureHighlightBanner(context),

                  const SizedBox(height: 22),

                  // 4. SECTION: BOOKINGS & BEAUTY SERVICES
                  _buildSectionHeader('Appointments & Services'),
                  const SizedBox(height: 8),
                  _buildCardGroup([
                    _buildMenuTile(
                      icon: Icons.calendar_today_outlined,
                      iconBg: AppTheme.primaryLight,
                      iconColor: AppTheme.primary,
                      title: 'My Appointments & History',
                      subtitle:
                          'Track upcoming visits & completed salon receipts',
                      badgeText: bookingCount > 0
                          ? '$bookingCount Active'
                          : null,
                      badgeColor: AppTheme.primaryLight,
                      badgeTextColor: AppTheme.primary,
                      onTap: onViewBookingsTap,
                    ),
                    // const Divider(
                    //   height: 1,
                    //   indent: 64,
                    //   endIndent: 16,
                    //   color: Color(0xFFF3EFEA),
                    // ),
                    // _buildMenuTile(
                    //   icon: Icons.spa_outlined,
                    //   iconBg: AppTheme.primaryLight,
                    //   iconColor: AppTheme.primary,
                    //   title: 'Book Services & Packages',
                    //   subtitle:
                    //       'Saree draping, facials, waxing & bridal combos',
                    //   onTap: onBookNewTap,
                    // ),
                  ]),

                  const SizedBox(height: 22),

                  // 5. SECTION: ADDRESS & TRANSACTIONS
                  _buildSectionHeader('Saved Details & Payments'),
                  const SizedBox(height: 8),
                  _buildCardGroup([
                    _buildMenuTile(
                      icon: Icons.location_on_outlined,
                      iconBg: const Color(0xFFFFF3E0),
                      iconColor: const Color(0xFFD97706),
                      title: 'Saved Doorstep Address',
                      subtitle:
                          (user?.address != null && user!.address!.isNotEmpty)
                          ? user.address!
                          : 'Bahadurpally, Hyderabad (Tap to set)',
                      trailingWidget: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryLight,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Manage',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.primary,
                          ),
                        ),
                      ),
                      onTap: () => _showAddressSheet(context, user),
                    ),
                    const Divider(
                      height: 1,
                      indent: 64,
                      endIndent: 16,
                      color: Color(0xFFF3EFEA),
                    ),
                    _buildMenuTile(
                      icon: Icons.account_balance_wallet_outlined,
                      iconBg: const Color(0xFFE8F5E9),
                      iconColor: const Color(0xFF059669),
                      title: 'Payments & Transactions',
                      subtitle:
                          '100% Pay after service • UPI, Cash, GPay • 0% Advance',
                      trailingWidget: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Details',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF059669),
                          ),
                        ),
                      ),
                      onTap: () => _showPaymentSheet(context),
                    ),
                    // if (isLoggedIn && user != null) ...[
                    //   const Divider(
                    //     height: 1,
                    //     indent: 64,
                    //     endIndent: 16,
                    //     color: Color(0xFFF3EFEA),
                    //   ),
                    //   _buildMenuTile(
                    //     icon: Icons.tune_outlined,
                    //     iconBg: AppTheme.primaryLight,
                    //     iconColor: AppTheme.primary,
                    //     title: 'Beauty & Styling Preferences',
                    //     subtitle: (user.notes != null && user.notes!.isNotEmpty)
                    //         ? user.notes!
                    //         : 'Skin sensitivity, box pleat drape preference',
                    //     onTap: () => _showEditProfileDialog(context, user),
                    //   ),
                    // ],
                  ]),

                  const SizedBox(height: 22),

                  // 6. SECTION: STUDIO & DIRECT ARTIST CONTACT
                  _buildSectionHeader('Studio & Artist Contact'),
                  const SizedBox(height: 8),
                  _buildCardGroup([
                    _buildMenuTile(
                      icon: Icons.storefront_outlined,
                      iconBg: AppTheme.primaryLight,
                      iconColor: AppTheme.primary,
                      title: 'Salon Studio Location',
                      subtitle: '${BusinessInfo.address} • Open 7 AM – 9 PM',
                      trailingWidget: OutlinedButton(
                        onPressed: UrlService.openGoogleMaps,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          side: const BorderSide(
                            color: AppTheme.primary,
                            width: 0.8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        child: const Text(
                          'Maps ↗',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.primary,
                          ),
                        ),
                      ),
                      onTap: UrlService.openGoogleMaps,
                    ),
                    const Divider(
                      height: 1,
                      indent: 64,
                      endIndent: 16,
                      color: Color(0xFFF3EFEA),
                    ),
                    _buildMenuTile(
                      icon: Icons.phone_outlined,
                      iconBg: AppTheme.primaryLight,
                      iconColor: AppTheme.primary,
                      title: 'Call Lead Artist Anusha',
                      subtitle:
                          '+91 ${BusinessInfo.phone1} / ${BusinessInfo.phone2}',
                      trailingWidget: OutlinedButton(
                        onPressed: () =>
                            UrlService.callPhone(BusinessInfo.phone1),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          side: const BorderSide(
                            color: AppTheme.primary,
                            width: 0.8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        child: const Text(
                          'Call 📞',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.primary,
                          ),
                        ),
                      ),
                      onTap: () => UrlService.callPhone(BusinessInfo.phone1),
                    ),
                    const Divider(
                      height: 1,
                      indent: 64,
                      endIndent: 16,
                      color: Color(0xFFF3EFEA),
                    ),
                    _buildMenuTile(
                      icon: Icons.chat_bubble_outline,
                      iconBg: const Color(0xFFE8F8EE),
                      iconColor: const Color(0xFF25D366),
                      title: 'WhatsApp Consultation',
                      subtitle: 'Share saree/blouse photos for styling advice',
                      trailingWidget: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F8EE),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Chat 💬',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF25D366),
                          ),
                        ),
                      ),
                      onTap: UrlService.openWhatsApp,
                    ),
                  ]),

                  const SizedBox(height: 22),

                  // 7. SECTION: QUALITY & HYGIENE ASSURANCE
                  _buildSectionHeader('Trust & Quality Standards'),
                  const SizedBox(height: 8),
                  _buildCardGroup([
                    _buildMenuTile(
                      icon: Icons.verified_user_outlined,
                      iconBg: AppTheme.primaryLight,
                      iconColor: AppTheme.primary,
                      title: 'Hygiene & Safety Standards',
                      subtitle:
                          '100% disposable bedsheets, single-use wax strips & sanitization',
                      onTap: () => _showHygieneSheet(context),
                    ),
                    const Divider(
                      height: 1,
                      indent: 64,
                      endIndent: 16,
                      color: Color(0xFFF3EFEA),
                    ),
                    _buildMenuTile(
                      icon: Icons.workspace_premium_outlined,
                      iconBg: AppTheme.primaryLight,
                      iconColor: AppTheme.primary,
                      title: 'About Lead Artist Anusha',
                      subtitle:
                          '6+ Years Experience • 1,200+ clients across Hyderabad',
                      onTap: () => _showAboutSheet(context),
                    ),
                  ]),

                  const SizedBox(height: 26),

                  // 8. ACCOUNT ACTION (Log Out or Sign In)
                  if (isLoggedIn)
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppTheme.error.withValues(alpha: 0.25),
                          width: 0.8,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.error.withValues(alpha: 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _showLogoutConfirmation(context),
                          borderRadius: BorderRadius.circular(14),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(
                                  Icons.logout_rounded,
                                  size: 16,
                                  color: AppTheme.error,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Log Out from Account',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: AppTheme.error,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primary.withValues(alpha: 0.22),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => LoginScreen(
                                onLoginSuccess: () => Navigator.pop(context),
                                onBrowseAsGuest: () => Navigator.pop(context),
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.login_rounded, size: 16),
                        label: const Text(
                          'Sign In / Register Account',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // HELPER WIDGETS
  // ---------------------------------------------------------------------------

  Widget _buildLoggedInProfileCard(BuildContext context, UserModel user) {
    final initial = user.name.trim().isNotEmpty
        ? user.name.trim().substring(0, 1).toUpperCase()
        : 'C';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF0EDE9), width: 1.0),
        boxShadow: _profileShadow,
      ),
      child: Column(
        children: [
          // Upper profile section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Avatar circle with double-layer luxury ring
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.primaryLight,
                    border: Border.all(
                      color: AppTheme.primary.withValues(alpha: 0.35),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primary.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: (user.photoUrl != null && user.photoUrl!.isNotEmpty)
                      ? ClipOval(
                          child: Image.network(
                            user.photoUrl!,
                            width: 58,
                            height: 58,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Text(
                              initial,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.primary,
                                fontFamily: 'serif',
                              ),
                            ),
                          ),
                        )
                      : Text(
                          initial,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.primary,
                            fontFamily: 'serif',
                          ),
                        ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              user.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.textPrimary,
                                fontFamily: 'serif',
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.successLight,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: AppTheme.success.withValues(alpha: 0.2),
                                width: 0.6,
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  size: 10,
                                  color: AppTheme.success,
                                ),
                                SizedBox(width: 3),
                                Text(
                                  'Verified',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w500,
                                    color: AppTheme.success,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          const Icon(
                            Icons.phone_outlined,
                            size: 12,
                            color: AppTheme.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '+91 ${user.phone}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => _showEditProfileDialog(context, user),
                  icon: const Icon(Icons.edit_outlined, size: 13),
                  label: const Text(
                    'Edit',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    side: BorderSide(
                      color: AppTheme.primary.withValues(alpha: 0.4),
                      width: 0.8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Lower info strip inside the profile card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFFAFAF9),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(18),
              ),
              border: Border(
                top: BorderSide(
                  color: AppTheme.border.withValues(alpha: 0.7),
                  width: 0.7,
                ),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.home_outlined,
                  size: 13,
                  color: AppTheme.primary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    (user.address != null && user.address!.isNotEmpty)
                        ? user.address!
                        : 'Bahadurpally, Hyderabad (Doorstep Active)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryLight,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'Doorstep Ready',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuestProfileCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF0EDE9), width: 1.0),
        boxShadow: _profileShadow,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.primaryLight,
                    border: Border.all(
                      color: AppTheme.primary.withValues(alpha: 0.25),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primary.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.person_outline,
                    color: AppTheme.primary,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome to Vaishnavi Beauty',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textPrimary,
                          fontFamily: 'serif',
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Sign in to track visits, save addresses & bridal offers',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w400,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Feature perks row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildPerkTag(Icons.home_outlined, 'Doorstep Salon'),
                _buildPerkTag(Icons.verified_outlined, '100% Sanitized'),
                _buildPerkTag(Icons.payments_outlined, 'Pay After Visit'),
              ],
            ),

            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => LoginScreen(
                        onLoginSuccess: () => Navigator.pop(context),
                        onBrowseAsGuest: () => Navigator.pop(context),
                      ),
                    ),
                  );
                },
                child: const Text('Sign In / Register Account →'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPerkTag(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAF9),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFEFECE8), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: AppTheme.primary),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w400,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // QUICK ACTION TABS (BOOKINGS, ADDRESS, PAYMENTS)
  // ---------------------------------------------------------------------------

  Widget _buildQuickActionTabs(
    BuildContext context,
    UserModel? user,
    int bookingCount,
  ) {
    return Row(
      children: [
        // Tab 1: Bookings
        Expanded(
          child: _buildQuickActionTab(
            icon: Icons.calendar_month_outlined,
            title: 'Bookings',
            subtitle: bookingCount > 0
                ? '$bookingCount Active'
                : 'View History',
            badgeText: bookingCount > 0 ? '$bookingCount' : null,
            iconColor: AppTheme.primary,
            bgColor: AppTheme.primaryLight,
            accentColor: AppTheme.primary,
            onTap: onViewBookingsTap,
          ),
        ),
        const SizedBox(width: 10),

        // Tab 2: Address
        Expanded(
          child: _buildQuickActionTab(
            icon: Icons.location_on_outlined,
            title: 'Address',
            subtitle: 'Doorstep Locality',
            badgeText: 'Home',
            iconColor: const Color(0xFFD97706),
            bgColor: const Color(0xFFFFF4E5),
            accentColor: const Color(0xFFD97706),
            onTap: () => _showAddressSheet(context, user),
          ),
        ),
        const SizedBox(width: 10),

        // Tab 3: Transactions / Payments
        Expanded(
          child: _buildQuickActionTab(
            icon: Icons.account_balance_wallet_outlined,
            title: 'Payments',
            subtitle: 'Pay After Visit',
            badgeText: '0% Adv',
            iconColor: const Color(0xFF059669),
            bgColor: const Color(0xFFE8F5E9),
            accentColor: const Color(0xFF059669),
            onTap: () => _showPaymentSheet(context),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionTab({
    required IconData icon,
    required String title,
    required String subtitle,
    String? badgeText,
    required Color iconColor,
    required Color bgColor,
    required Color accentColor,
    required VoidCallback? onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF0EDE9), width: 1.0),
        boxShadow: _tabShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row with squircle icon and badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Icon(icon, size: 18, color: iconColor),
                    ),
                    if (badgeText != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: bgColor,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: accentColor.withValues(alpha: 0.25),
                            width: 0.7,
                          ),
                        ),
                        child: Text(
                          badgeText,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w500,
                            color: accentColor,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                    letterSpacing: -0.1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w400,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                // Subtle colored bottom bar indicator
                Container(
                  height: 2,
                  width: 22,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SIGNATURE HIGHLIGHT BANNER
  // ---------------------------------------------------------------------------

  Widget _buildSignatureHighlightBanner(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.goldAccent.withValues(alpha: 0.35),
          width: 0.9,
        ),
        boxShadow: _cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onBookNewTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppTheme.goldLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.goldAccent.withValues(alpha: 0.3),
                      width: 0.8,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.auto_awesome,
                    size: 20,
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Exclusive Doorstep Salon Service',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textPrimary,
                          fontFamily: 'serif',
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Lead Artist Anusha visits your home with full sanitized kit. Zero travel fee in Bahadurpally.',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: AppTheme.textSecondary,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 13,
                  color: AppTheme.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SECTION HEADERS & CARD GROUPS
  // ---------------------------------------------------------------------------

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 2),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: AppTheme.textMuted,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _buildCardGroup(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF0EDE9), width: 1.0),
        boxShadow: _cardShadow,
      ),
      child: Column(children: children),
    );
  }

  Widget _buildMenuTile({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    String? badgeText,
    Color? badgeColor,
    Color? badgeTextColor,
    Widget? trailingWidget,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 19, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        if (badgeText != null) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: badgeColor ?? AppTheme.primaryLight,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              badgeText,
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w500,
                                color: badgeTextColor ?? AppTheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w400,
                        color: AppTheme.textSecondary,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (trailingWidget != null)
                trailingWidget
              else
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: Color(0xFFC7C2BE),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentModeTile({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAF9),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFECE8E4), width: 0.8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppTheme.primaryLight,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, size: 16, color: AppTheme.primary),
          ),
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
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: AppTheme.textSecondary,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHygieneFeature({
    required IconData icon,
    required String title,
    required String desc,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: AppTheme.primaryLight,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: AppTheme.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                desc,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w400,
                  color: AppTheme.textSecondary,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
