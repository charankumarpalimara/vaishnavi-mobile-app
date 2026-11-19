import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import 'local_storage_service.dart';

class AuthService extends ChangeNotifier {
  static final AuthService instance = AuthService._internal();

  AuthService._internal();

  UserModel? _currentUser;
  bool _initialized = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isInitialized => _initialized;

  /// Initializes auth state by loading persisted user from local storage
  Future<void> init() async {
    if (_initialized) return;
    try {
      final savedUser = await LocalStorageService.loadUser();
      if (savedUser != null) {
        _currentUser = savedUser;
      }
    } catch (_) {}
    _initialized = true;
    notifyListeners();
  }

  /// Sign In using Email or Phone Number and Password
  Future<bool> signIn({
    required String identifier,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final cleanId = identifier.trim();
    final cleanPass = password.trim();

    if (cleanId.isEmpty) {
      throw Exception('Please enter your email address or mobile number.');
    }
    if (cleanPass.isEmpty) {
      throw Exception('Please enter your password.');
    }

    final accounts = await LocalStorageService.loadRegisteredAccounts();
    final isEmail = cleanId.contains('@');

    UserModel? matchedUser;
    for (final acc in accounts) {
      if (isEmail) {
        if (acc.email != null &&
            acc.email!.toLowerCase() == cleanId.toLowerCase()) {
          matchedUser = acc;
          break;
        }
      } else {
        if (acc.phone == cleanId) {
          matchedUser = acc;
          break;
        }
      }
    }

    if (matchedUser != null) {
      if (matchedUser.password != null &&
          matchedUser.password!.isNotEmpty &&
          matchedUser.password != cleanPass) {
        throw Exception('Incorrect password. Please verify and try again.');
      }
      _currentUser = matchedUser;
    } else {
      // First-time sign in with identifier:
      final phone = isEmail ? '9876543210' : cleanId;
      final email = isEmail ? cleanId : 'client@gmail.com';
      final name = isEmail
          ? (cleanId.split('@').first.isNotEmpty
              ? cleanId.split('@').first
              : 'Valued Client')
          : 'Valued Client';

      _currentUser = UserModel(
        id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        phone: phone,
        email: email,
        password: cleanPass,
        address: 'Bahadurpally, Hyderabad',
        notes: 'Doorstep beauty services preference.',
        createdAt: DateTime.now(),
      );

      // Save to registered accounts list
      await LocalStorageService.saveRegisteredAccount(_currentUser!);
    }

    // Save active profile
    await LocalStorageService.saveUser(_currentUser!);
    notifyListeners();
    return true;
  }

  /// Register a new account with Name, Phone Number, Email, and Password
  Future<bool> register({
    required String name,
    required String phone,
    required String email,
    required String password,
    String? address,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final cleanName = name.trim();
    final cleanPhone = phone.trim();
    final cleanEmail = email.trim();
    final cleanPass = password.trim();
    final cleanAddress = (address != null && address.trim().isNotEmpty)
        ? address.trim()
        : 'Bahadurpally, Hyderabad';

    if (cleanName.isEmpty) {
      throw Exception('Please enter your full name.');
    }
    if (cleanPhone.length < 10) {
      throw Exception('Please enter a valid 10-digit mobile number.');
    }
    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      throw Exception('Please enter a valid email address.');
    }
    if (cleanPass.length < 6) {
      throw Exception('Password must be at least 6 characters long.');
    }

    _currentUser = UserModel(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: cleanName,
      phone: cleanPhone,
      email: cleanEmail,
      password: cleanPass,
      address: cleanAddress,
      notes: 'Registered customer for doorstep beauty visits.',
      createdAt: DateTime.now(),
    );

    // Save to accounts registry and active profile
    await LocalStorageService.saveRegisteredAccount(_currentUser!);
    await LocalStorageService.saveUser(_currentUser!);

    notifyListeners();
    return true;
  }

  /// Backward-compatible login helper
  Future<bool> login({
    required String phone,
    String? name,
    String? email,
    String? address,
  }) async {
    return register(
      name: (name != null && name.trim().isNotEmpty)
          ? name.trim()
          : 'Vaishnavi Client',
      phone: phone.trim(),
      email: (email != null && email.trim().isNotEmpty)
          ? email.trim()
          : 'client@gmail.com',
      password: 'password123',
      address: address,
    );
  }

  /// Updates profile details for active user
  Future<void> updateProfile({
    required String name,
    required String phone,
    String? email,
    String? address,
    String? notes,
    String? photoUrl,
  }) async {
    if (_currentUser == null) return;

    _currentUser = _currentUser!.copyWith(
      name: name.trim(),
      phone: phone.trim(),
      email: email?.trim(),
      address: address?.trim(),
      notes: notes?.trim(),
      photoUrl: photoUrl,
    );

    await LocalStorageService.saveRegisteredAccount(_currentUser!);
    await LocalStorageService.saveUser(_currentUser!);
    notifyListeners();
  }

  /// Signs out the user and clears active local session
  Future<void> logout() async {
    _currentUser = null;
    await LocalStorageService.clearUser();
    notifyListeners();
  }
}
