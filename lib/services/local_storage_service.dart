import 'dart:convert';
import 'dart:io';
import '../core/constants/app_constants.dart';
import '../models/user_model.dart';

class LocalStorageService {
  static const String _userFileName = AppStorageKeys.userProfile;
  static const String _accountsFileName = AppStorageKeys.accounts;

  /// Resolves the persistent application storage file
  static Future<File?> _getFile(String fileName) async {
    try {
      Directory? targetDir;

      // 1. Resolve iOS / macOS app sandbox Documents or Library directory
      final homePath = Platform.environment['HOME'];
      if (homePath != null && homePath.isNotEmpty) {
        final docsDir = Directory('$homePath/Documents');
        if (await docsDir.exists()) {
          targetDir = docsDir;
        } else {
          final libDir = Directory('$homePath/Library');
          if (await libDir.exists()) {
            targetDir = libDir;
          }
        }
      }

      // 2. Resolve Android standard application files directory
      if (targetDir == null) {
        final androidDir = Directory(
          '/data/data/com.example.vaishnavi_beauty/files',
        );
        if (await androidDir.exists()) {
          targetDir = androidDir;
        }
      }

      // 3. Fallback to system temporary directory (cross-platform)
      targetDir ??= Directory.systemTemp;

      return File('${targetDir.path}/$fileName');
    } catch (_) {
      try {
        return File('${Directory.systemTemp.path}/$fileName');
      } catch (_) {
        return null;
      }
    }
  }

  /// Persists the active user details to local storage
  static Future<void> saveUser(UserModel user) async {
    try {
      final file = await _getFile(_userFileName);
      if (file != null) {
        final jsonString = jsonEncode(user.toJson());
        await file.writeAsString(jsonString, flush: true);
      }
    } catch (_) {}
  }

  /// Loads the persisted user details from local storage
  static Future<UserModel?> loadUser() async {
    try {
      final file = await _getFile(_userFileName);
      if (file != null && await file.exists()) {
        final content = await file.readAsString();
        if (content.trim().isNotEmpty) {
          final Map<String, dynamic> data = jsonDecode(content);
          return UserModel.fromJson(data);
        }
      }
    } catch (_) {}
    return null;
  }

  /// Removes the persisted active user details from local storage on logout
  static Future<void> clearUser() async {
    try {
      final file = await _getFile(_userFileName);
      if (file != null && await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }

  /// Saves or updates a registered account in local storage
  static Future<void> saveRegisteredAccount(UserModel user) async {
    try {
      final accounts = await loadRegisteredAccounts();
      final index = accounts.indexWhere(
        (a) =>
            (a.phone.isNotEmpty && a.phone == user.phone) ||
            (a.email != null &&
                user.email != null &&
                a.email!.toLowerCase() == user.email!.toLowerCase()),
      );

      if (index >= 0) {
        accounts[index] = user;
      } else {
        accounts.add(user);
      }

      final file = await _getFile(_accountsFileName);
      if (file != null) {
        final jsonList = accounts.map((u) => u.toJson()).toList();
        await file.writeAsString(jsonEncode(jsonList), flush: true);
      }
    } catch (_) {}
  }

  /// Loads all registered accounts from local storage
  static Future<List<UserModel>> loadRegisteredAccounts() async {
    try {
      final file = await _getFile(_accountsFileName);
      if (file != null && await file.exists()) {
        final content = await file.readAsString();
        if (content.trim().isNotEmpty) {
          final List<dynamic> list = jsonDecode(content);
          return list.map((item) => UserModel.fromJson(item)).toList();
        }
      }
    } catch (_) {}
    return [];
  }
}
