import 'package:flutter/foundation.dart';
import '../core/network/api_client.dart';
import '../core/network/api_endpoints.dart';
import '../models/user_model.dart';
import 'local_storage_service.dart';
import 'push_notification_service.dart';

class _ServerAuthException implements Exception {
  final String message;
  const _ServerAuthException(this.message);
  @override
  String toString() => message;
}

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
        final token = savedUser.token;
        if (token != null && token.isNotEmpty) {
          ApiClient.instance.setAuthToken(token);
        } else {
          ApiClient.instance.setAuthToken(savedUser.id);
        }

        // Fetch latest profile from backend and sync local storage
        refreshProfile();
      }
    } catch (_) {}
    _initialized = true;
    notifyListeners();
  }

  /// Fetches latest profile from backend API and updates local storage
  Future<void> refreshProfile() async {
    try {
      if (_currentUser?.token == null || _currentUser!.token!.isEmpty) return;
      final endpoint = _currentUser!.role == 'admin'
          ? ApiEndpoints.authMe
          : ApiEndpoints.userProfile;
      final response = await ApiClient.instance.get<Map<String, dynamic>>(
        endpoint,
        timeout: const Duration(seconds: 8),
      );
      if (response.success && response.data != null && _currentUser != null) {
        final profile = response.data!;
        _currentUser = _currentUser!.copyWith(
          name: profile['name']?.toString() ?? _currentUser!.name,
          phone: profile['phone']?.toString() ?? _currentUser!.phone,
          email: profile['email']?.toString() ?? _currentUser!.email,
          address: profile['address']?.toString() ?? _currentUser!.address,
          notes: profile['notes']?.toString() ?? _currentUser!.notes,
          photoUrl: profile['photoUrl']?.toString() ?? _currentUser!.photoUrl,
          role: profile['role']?.toString() ?? _currentUser!.role,
        );
        await LocalStorageService.saveUser(_currentUser!);
        await LocalStorageService.saveRegisteredAccount(_currentUser!);
        notifyListeners();
      }
    } catch (_) {
      // Keep cached local profile if network request fails
    }
  }

  /// Sign In using Email or Phone Number and Password
  Future<bool> signIn({
    required String identifier,
    required String password,
  }) async {
    final cleanId = identifier.trim();
    final cleanPass = password.trim();

    if (cleanId.isEmpty) {
      throw Exception('Please enter your email address or mobile number.');
    }
    if (cleanPass.isEmpty) {
      throw Exception('Please enter your password.');
    }

    final isEmail = cleanId.contains('@');
    final isAdmin = cleanId.toLowerCase() == 'admin' || cleanId.toLowerCase() == 'anusha';

    // 1. Try Live Backend API First
    try {
      if (isAdmin) {
        // Admin login flow
        final response = await ApiClient.instance.post<Map<String, dynamic>>(
          ApiEndpoints.authLogin,
          body: {
            'username': cleanId,
            'password': cleanPass,
          },
        );

        if (response.success && response.data != null) {
          final data = response.data!;
          final token = data['token']?.toString();
          final userMap = data['user'] as Map<String, dynamic>? ?? {};

          _currentUser = UserModel(
            id: userMap['id']?.toString() ?? 'admin-1',
            name: userMap['name']?.toString() ?? 'Administrator',
            phone: userMap['phone']?.toString() ?? cleanId,
            token: token,
            role: 'admin',
            createdAt: DateTime.now(),
          );

          if (token != null) {
            ApiClient.instance.setAuthToken(token);
          }
          await LocalStorageService.saveUser(_currentUser!);
          notifyListeners();
          return true;
        } else {
          final msg = response.message ?? 'Invalid administrator credentials.';
          if (response.statusCode != null) {
            throw _ServerAuthException(msg);
          }
          throw Exception(msg);
        }
      } else {
        // Client / User login flow
        String phoneParam = cleanId;
        if (!isEmail) {
          final digits = cleanId.replaceAll(RegExp(r'\D'), '');
          if (digits.length >= 10) {
            phoneParam = digits.substring(digits.length - 10);
          } else if (digits.isNotEmpty) {
            phoneParam = digits;
          }
        }

        final body = <String, dynamic>{
          'password': cleanPass,
        };
        if (isEmail) {
          body['email'] = cleanId;
        } else {
          body['phone'] = phoneParam;
        }

        final response = await ApiClient.instance.post<Map<String, dynamic>>(
          ApiEndpoints.authUserLogin,
          body: body,
        );

        if (response.success && response.data != null) {
          final data = response.data!;
          final token = data['token']?.toString();
          final userMap = data['user'] as Map<String, dynamic>? ?? {};

          // Merge with any existing local profile to preserve address/email
          final accounts = await LocalStorageService.loadRegisteredAccounts();
          UserModel? existingLocal;
          for (final a in accounts) {
            if (a.phone == phoneParam ||
                (a.email != null && isEmail && a.email!.toLowerCase() == cleanId.toLowerCase())) {
              existingLocal = a;
              break;
            }
          }

          final resolvedEmail = (userMap['email'] != null &&
                  userMap['email'].toString().isNotEmpty)
              ? userMap['email'].toString()
              : (isEmail
                  ? cleanId
                  : (existingLocal?.email != null &&
                          existingLocal!.email!.isNotEmpty
                      ? existingLocal.email
                      : 'client@gmail.com'));
          final resolvedAddress = (userMap['address'] != null &&
                  userMap['address'].toString().isNotEmpty)
              ? userMap['address'].toString()
              : (existingLocal?.address != null &&
                      existingLocal!.address!.isNotEmpty
                  ? existingLocal.address
                  : 'Bahadurpally, Hyderabad');

          final resolvedName = (userMap['name'] != null && userMap['name'].toString().isNotEmpty)
              ? userMap['name'].toString()
              : (existingLocal != null && existingLocal.name.isNotEmpty
                  ? existingLocal.name
                  : (isEmail ? cleanId.split('@').first : 'Valued Customer'));

          _currentUser = UserModel(
            id: userMap['id']?.toString() ??
                (existingLocal != null && existingLocal.id.isNotEmpty
                    ? existingLocal.id
                    : 'usr_${DateTime.now().millisecondsSinceEpoch}'),
            name: resolvedName,
            phone: userMap['phone']?.toString() ?? phoneParam,
            email: resolvedEmail,
            password: cleanPass,
            address: resolvedAddress,
            notes: existingLocal?.notes,
            token: token,
            role: userMap['role']?.toString() ?? 'user',
            createdAt: existingLocal?.createdAt ?? DateTime.now(),
          );

          if (token != null) {
            ApiClient.instance.setAuthToken(token);
          }
          await LocalStorageService.saveUser(_currentUser!);
          await LocalStorageService.saveRegisteredAccount(_currentUser!);
          await refreshProfile();
          PushNotificationService.instance.syncTokenWithBackend();
          notifyListeners();
          return true;
        } else {
          final msg =
              response.message ??
              'Authentication failed. Please verify your details.';
          if (response.statusCode != null) {
            throw _ServerAuthException(msg);
          }
          throw Exception(msg);
        }
      }
    } catch (e) {
      if (e is _ServerAuthException) {
        rethrow;
      }
      final errStr = e.toString();
      if (errStr.contains('credentials') ||
          errStr.contains('password') ||
          errStr.contains('Please enter') ||
          errStr.contains('Authentication failed') ||
          errStr.contains('deactivated') ||
          errStr.contains('No account found') ||
          errStr.contains('failed')) {
        rethrow;
      }

      // 2. Offline / Network error fallback: verify against local registered accounts
      final accounts = await LocalStorageService.loadRegisteredAccounts();
      UserModel? matchedUser;
      for (final acc in accounts) {
        if (isEmail) {
          if (acc.email != null && acc.email!.toLowerCase() == cleanId.toLowerCase()) {
            matchedUser = acc;
            break;
          }
        } else {
          final digits = cleanId.replaceAll(RegExp(r'\D'), '');
          final accDigits = acc.phone.replaceAll(RegExp(r'\D'), '');
          if (acc.phone == cleanId ||
              (digits.length >= 8 && accDigits.endsWith(digits))) {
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
        if (matchedUser.token != null) {
          ApiClient.instance.setAuthToken(matchedUser.token);
        }
        await LocalStorageService.saveUser(_currentUser!);
        notifyListeners();
        return true;
      }

      // If neither backend nor local match found:
      throw Exception(
          'Unable to reach authentication server. Please check your internet connection.');
    }
  }

  /// Register a new account with Name, Phone Number, Email, Password, and optional Address
  Future<bool> register({
    required String name,
    required String phone,
    required String email,
    required String password,
    String? address,
  }) async {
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
    if (cleanPhone.length < 8) {
      throw Exception('Please enter a valid mobile number.');
    }
    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      throw Exception('Please enter a valid email address.');
    }
    if (cleanPass.length < 6) {
      throw Exception('Password must be at least 6 characters long.');
    }

    String? token;
    String userId = 'usr_${DateTime.now().millisecondsSinceEpoch}';

    // 1. Register with Live Backend API
    final regResponse = await ApiClient.instance.post<Map<String, dynamic>>(
      ApiEndpoints.authRegister,
      body: {
        'name': cleanName,
        'phone': cleanPhone,
        'email': cleanEmail,
        'password': cleanPass,
        'address': cleanAddress,
      },
    );

    if (!regResponse.success) {
      throw Exception(
        regResponse.message ??
            'Unable to reach server. Please check your internet connection or server status.',
      );
    }

    if (regResponse.data != null) {
      token = regResponse.data!['token']?.toString();
      final regUser = regResponse.data!['user'] as Map<String, dynamic>?;
      if (regUser != null && regUser['id'] != null) {
        userId = regUser['id'].toString();
      } else if (regResponse.data!['id'] != null) {
        userId = regResponse.data!['id'].toString();
      }
    }

    // 2. Fallback: obtain JWT token via login only if register didn't return one
    if (token == null || token.isEmpty) {
      final loginResponse = await ApiClient.instance.post<Map<String, dynamic>>(
        ApiEndpoints.authUserLogin,
        body: {
          'phone': cleanPhone,
          'password': cleanPass,
        },
      );

      if (!loginResponse.success) {
        throw Exception(
          loginResponse.message ?? 'Authentication failed for registered account.',
        );
      }

      if (loginResponse.data != null) {
        token = loginResponse.data!['token']?.toString();
        final userObj = loginResponse.data!['user'] as Map<String, dynamic>?;
        if (userObj != null && userObj['id'] != null) {
          userId = userObj['id'].toString();
        }
      }
    }

    _currentUser = UserModel(
      id: userId,
      name: cleanName,
      phone: cleanPhone,
      email: cleanEmail,
      password: cleanPass,
      address: cleanAddress,
      token: token,
      role: 'user',
      notes: 'Registered client for doorstep beauty visits.',
      createdAt: DateTime.now(),
    );

    if (token != null) {
      ApiClient.instance.setAuthToken(token);
    } else {
      ApiClient.instance.setAuthToken(_currentUser!.id);
    }

    // Save to accounts registry and active profile, then sync with profile API
    await LocalStorageService.saveRegisteredAccount(_currentUser!);
    await LocalStorageService.saveUser(_currentUser!);
    await refreshProfile();
    PushNotificationService.instance.syncTokenWithBackend();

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

  /// Updates profile details (and optional local image file) for active user
  Future<void> updateProfile({
    String? name,
    String? phone,
    String? email,
    String? address,
    String? notes,
    String? photoUrl,
    String? imageFilePath,
    String? password,
  }) async {
    if (_currentUser == null) return;

    _currentUser = _currentUser!.copyWith(
      name: name != null && name.trim().isNotEmpty ? name.trim() : _currentUser!.name,
      phone: phone != null && phone.trim().isNotEmpty ? phone.trim() : _currentUser!.phone,
      email: email != null ? email.trim() : _currentUser!.email,
      address: address != null ? address.trim() : _currentUser!.address,
      notes: notes != null ? notes.trim() : _currentUser!.notes,
      photoUrl: photoUrl ?? _currentUser!.photoUrl,
      password: (password != null && password.trim().isNotEmpty)
          ? password.trim()
          : _currentUser!.password,
    );

    await LocalStorageService.saveRegisteredAccount(_currentUser!);
    await LocalStorageService.saveUser(_currentUser!);

    // Sync to backend if online and token available
    if (_currentUser?.token != null && _currentUser!.token!.isNotEmpty) {
      final hasLocalImage =
          imageFilePath != null && imageFilePath.trim().isNotEmpty;

      final response = hasLocalImage
          ? await ApiClient.instance.uploadFile<Map<String, dynamic>>(
              ApiEndpoints.userProfile,
              filePath: imageFilePath.trim(),
              method: 'PATCH',
              fieldName: 'image',
              fields: {
                'name': name?.trim() ?? _currentUser!.name,
                'phone': phone?.trim() ?? _currentUser!.phone,
                if ((email?.trim() ?? _currentUser?.email) != null)
                  'email': (email?.trim() ?? _currentUser?.email)!,
                if ((address?.trim() ?? _currentUser?.address) != null)
                  'address': (address?.trim() ?? _currentUser?.address)!,
                if ((notes?.trim() ?? _currentUser?.notes) != null)
                  'notes': (notes?.trim() ?? _currentUser?.notes)!,
                if (password != null && password.trim().isNotEmpty)
                  'password': password.trim(),
              },
            )
          : await ApiClient.instance.patch<Map<String, dynamic>>(
              ApiEndpoints.userProfile,
              body: {
                'name': name?.trim() ?? _currentUser!.name,
                'phone': phone?.trim() ?? _currentUser!.phone,
                'email': email?.trim() ?? _currentUser?.email,
                'address': address?.trim() ?? _currentUser?.address,
                'notes': notes?.trim() ?? _currentUser?.notes,
                'photoUrl': photoUrl ?? _currentUser?.photoUrl,
                if (password != null && password.trim().isNotEmpty)
                  'password': password.trim(),
              },
            );

      if (!response.success) {
        throw Exception(
          response.message ?? 'Failed to update profile details.',
        );
      }
      if (response.data != null) {
        final profile = response.data!;
        _currentUser = _currentUser!.copyWith(
          name: profile['name']?.toString() ?? _currentUser!.name,
          phone: profile['phone']?.toString() ?? _currentUser!.phone,
          email: profile['email']?.toString() ?? _currentUser!.email,
          address: profile['address']?.toString() ?? _currentUser!.address,
          notes: profile['notes']?.toString() ?? _currentUser!.notes,
          photoUrl: profile['photoUrl']?.toString() ?? _currentUser!.photoUrl,
        );
        await LocalStorageService.saveRegisteredAccount(_currentUser!);
        await LocalStorageService.saveUser(_currentUser!);
      }
    }

    notifyListeners();
  }

  /// Updates password for authenticated user via /api/user/profile/password
  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (_currentUser == null) {
      throw Exception('Please sign in to update your password.');
    }

    final cleanCurrent = currentPassword.trim();
    final cleanNew = newPassword.trim();

    if (cleanNew.length < 6) {
      throw Exception('New password must be at least 6 characters.');
    }

    if (_currentUser?.token != null && _currentUser!.token!.isNotEmpty) {
      final response = await ApiClient.instance.patch<Map<String, dynamic>>(
        ApiEndpoints.userProfilePassword,
        body: {
          if (cleanCurrent.isNotEmpty) 'currentPassword': cleanCurrent,
          'newPassword': cleanNew,
        },
      );
      if (!response.success) {
        throw Exception(
          response.message ?? 'Failed to update password. Please try again.',
        );
      }
    }

    _currentUser = _currentUser!.copyWith(password: cleanNew);
    await LocalStorageService.saveRegisteredAccount(_currentUser!);
    await LocalStorageService.saveUser(_currentUser!);
    notifyListeners();
  }

  /// Signs out the user and clears active local session
  Future<void> logout() async {
    _currentUser = null;
    ApiClient.instance.setAuthToken(null);
    await LocalStorageService.clearUser();
    notifyListeners();
  }

  /// Requests a 6-digit password reset OTP for email or phone
  Future<Map<String, dynamic>> requestPasswordResetOtp(String identifier) async {
    final cleanId = identifier.trim();
    if (cleanId.isEmpty) {
      throw Exception('Please enter your email address or mobile number.');
    }

    final response = await ApiClient.instance.post<Map<String, dynamic>>(
      ApiEndpoints.authForgotPassword,
      body: {'identifier': cleanId},
    );

    if (!response.success) {
      throw Exception(
        response.message ?? 'Could not send password reset OTP. Please try again.',
      );
    }

    return response.data ?? <String, dynamic>{};
  }

  /// Verifies the 6-digit password reset OTP
  Future<bool> verifyResetOtp({
    required String identifier,
    required String otp,
  }) async {
    final cleanId = identifier.trim();
    final cleanOtp = otp.trim();
    if (cleanId.isEmpty) {
      throw Exception('Please enter your email address or mobile number.');
    }
    if (cleanOtp.length != 6) {
      throw Exception('Please enter a valid 6-digit OTP.');
    }

    final response = await ApiClient.instance.post<Map<String, dynamic>>(
      ApiEndpoints.authVerifyResetOtp,
      body: {
        'identifier': cleanId,
        'otp': cleanOtp,
      },
    );

    if (!response.success) {
      throw Exception(
        response.message ?? 'Invalid or expired OTP. Please try again.',
      );
    }

    return true;
  }

  /// Resets user password using verified OTP
  Future<void> resetPassword({
    required String identifier,
    required String otp,
    required String newPassword,
  }) async {
    final cleanId = identifier.trim();
    final cleanOtp = otp.trim();
    final cleanPassword = newPassword.trim();

    if (cleanId.isEmpty) {
      throw Exception('Please enter your email address or mobile number.');
    }
    if (cleanOtp.length != 6) {
      throw Exception('Please enter a valid 6-digit OTP.');
    }
    if (cleanPassword.length < 6) {
      throw Exception('New password must be at least 6 characters.');
    }

    final response = await ApiClient.instance.post<Map<String, dynamic>>(
      ApiEndpoints.authResetPassword,
      body: {
        'identifier': cleanId,
        'otp': cleanOtp,
        'newPassword': cleanPassword,
      },
    );

    if (!response.success) {
      throw Exception(
        response.message ?? 'Failed to reset password. Please try again.',
      );
    }
  }
}
