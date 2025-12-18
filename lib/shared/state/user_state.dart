import 'package:flutter/foundation.dart';

class UserState extends ChangeNotifier {
  bool _isLoggedIn = false;
  bool _isFirstRun = true;
  
  // Avatar Configuration
  Map<String, dynamic> _avatarConfig = {};
  
  // Identity
  String? _pronouns;
  String? _displayName;

  bool get isLoggedIn => _isLoggedIn;
  bool get isFirstRun => _isFirstRun;
  Map<String, dynamic> get avatarConfig => _avatarConfig;
  String? get pronouns => _pronouns;
  String? get displayName => _displayName;

  void login(String email, String password) {
    // Stub: simulate login
    _isLoggedIn = true;
    notifyListeners();
  }

  void signup(String email, String password) {
    // Stub: simulate signup
    _isLoggedIn = true;
    notifyListeners();
  }

  void setAvatarConfig(Map<String, dynamic> config) {
    _avatarConfig = config;
    notifyListeners();
  }

  void setIdentity({String? pronouns, String? name}) {
    if (pronouns != null) _pronouns = pronouns;
    if (name != null) _displayName = name;
    notifyListeners();
  }

  void completeOnboarding() {
    _isFirstRun = false;
    notifyListeners();
  }

  void logout() {
    _isLoggedIn = false;
    _isFirstRun = true; // For demo purposes, allow reset to Welcome
    notifyListeners();
  }
}
