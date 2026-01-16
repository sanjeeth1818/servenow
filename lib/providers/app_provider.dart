import 'package:flutter/material.dart';
import 'package:servenow/services/auth_service.dart';
import 'package:geolocator/geolocator.dart';

class AppProvider with ChangeNotifier {
  dynamic _currentUser;
  String? _userType;
  Position? _currentPosition;
  bool _isLoading = false;

  dynamic get currentUser => _currentUser;
  dynamic get user => _currentUser;
  String? get userType => _userType;
  Position? get currentPosition => _currentPosition;
  bool get isLoading => _isLoading;

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<void> loadUser() async {
    _currentUser = await AuthService.getCurrentUser();
    _userType = await AuthService.getUserType();
    notifyListeners();
  }

  void setUser(dynamic user, String type) {
    _currentUser = user;
    _userType = type;
    notifyListeners();
  }

  void updateUser(dynamic user) {
    _currentUser = user;
    notifyListeners();
  }

  void setPosition(Position position) {
    _currentPosition = position;
    notifyListeners();
  }

  Future<void> logout() async {
    await AuthService.logout();
    _currentUser = null;
    _userType = null;
    _currentPosition = null;
    notifyListeners();
  }
}

