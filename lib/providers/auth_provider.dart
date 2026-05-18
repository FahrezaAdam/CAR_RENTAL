import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final _service = AuthService.instance;
  UserModel? _user;
  bool _isLoading = false, _isLoggedIn = false;
  String? _error;

  UserModel? get user      => _user;
  bool get isLoading       => _isLoading;
  bool get isLoggedIn      => _isLoggedIn;
  bool get isAdmin         => _user?.isAdmin ?? false;
  String? get error        => _error;

  Future<void> checkAuth() async {
    _isLoggedIn = await _service.isLoggedIn();
    if (_isLoggedIn) _user = await _service.getLocalUser();
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true; _error = null; notifyListeners();
    try {
      final res = await _service.login(email, password);
      _user = res['user']; _isLoggedIn = true;
      _isLoading = false; notifyListeners(); return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false; notifyListeners(); return false;
    }
  }

  Future<bool> register({required String name, required String email,
      required String password, String? phone}) async {
    _isLoading = true; _error = null; notifyListeners();
    try {
      await _service.register(name: name, email: email,
          password: password, phone: phone);
      _isLoading = false; notifyListeners(); return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false; notifyListeners(); return false;
    }
  }

  Future<void> logout() async {
    await _service.logout();
    _user = null; _isLoggedIn = false; notifyListeners();
  }
}