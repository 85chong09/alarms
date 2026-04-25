import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';
import '../services/storage_service.dart';

class AuthProvider with ChangeNotifier {
  final StorageService _storageService;
  User? _currentUser;
  bool _isInitialized = false;
  String? _error;

  static const String _currentUserIdKey = 'lifecycle_reminder_current_user_id';

  AuthProvider({required StorageService storageService})
      : _storageService = storageService {
    _init();
  }

  User? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isInitialized => _isInitialized;
  String? get error => _error;

  Future<void> _init() async {
    try {
      await _storageService.init();
      await _loadCurrentUser();
      _isInitialized = true;
      _error = null;
    } catch (e) {
      _error = e.toString();
      debugPrint('AuthProvider 初始化失败: $e');
    } finally {
      notifyListeners();
    }
  }

  Future<void> _loadCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt(_currentUserIdKey);
    if (userId != null) {
      _currentUser = await _storageService.getUserById(userId);
    }
  }

  Future<bool> login(String username, String password) async {
    try {
      _error = null;
      final user = await _storageService.getUserByUsername(username);
      
      if (user == null) {
        _error = '用户名不存在';
        notifyListeners();
        return false;
      }

      final passwordHash = _hashPassword(password);
      if (user.passwordHash != passwordHash) {
        _error = '密码错误';
        notifyListeners();
        return false;
      }

      _currentUser = user;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_currentUserIdKey, user.id!);
      notifyListeners();
      return true;
    } catch (e) {
      _error = '登录失败: $e';
      debugPrint('登录错误: $e');
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String username, String password, {String? email}) async {
    try {
      _error = null;
      
      final existingUser = await _storageService.getUserByUsername(username);
      if (existingUser != null) {
        _error = '用户名已存在';
        notifyListeners();
        return false;
      }

      final passwordHash = _hashPassword(password);
      final newUser = User(
        username: username,
        passwordHash: passwordHash,
        email: email?.isNotEmpty == true ? email : null,
        createdAt: DateTime.now(),
      );

      final userId = await _storageService.insertUser(newUser);
      final savedUser = await _storageService.getUserById(userId);
      
      if (savedUser != null) {
        _currentUser = savedUser;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt(_currentUserIdKey, userId);
        notifyListeners();
        return true;
      }
      
      _error = '注册失败，请重试';
      notifyListeners();
      return false;
    } catch (e) {
      _error = '注册失败: $e';
      debugPrint('注册错误: $e');
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserIdKey);
    notifyListeners();
  }

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final base64Str = base64.encode(bytes);
    return 'hash_$base64Str';
  }
}
