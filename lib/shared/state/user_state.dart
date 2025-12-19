import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cookie_bookie/features/auth/repositories/auth_repository.dart';
import 'package:cookie_bookie/features/avatar/models/avatar_config.dart';

class UserState extends ChangeNotifier {
  final AuthRepository _authRepo;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  User? _user;
  User? get currentUser => _user; 
  String get currentUserId => _user?.uid ?? (_isOffline ? "offline_dev_user" : "");
  
  // Avatar
  AvatarConfig _avatarConfig = AvatarConfig.defaultPlayful();
  AvatarConfig get avatarConfig => _avatarConfig;

  
  Map<String, dynamic> _profileData = {};
  bool _localOnboardingComplete = false; // Aggressive local override
  
  
  bool get isLoggedIn => _user != null || _isOffline; // Moved logic here

  // If no 'completedOnboarding' flag in profile, assume first run/onboarding needed
  // Check local override first to prevent loop
  bool get isFirstRun {
     if (_localOnboardingComplete) return false;
     return isLoggedIn && (_profileData['onboardingCompleted'] != true);
  }
  
  String? get pronouns => _profileData['pronouns'];
  String? get username => _profileData['username'];
  String? get displayName => _profileData['displayName'] ?? username; // Fallback logic

  UserState(this._authRepo) {
    debugPrint("UserState: Created");
    _authRepo.authStateChanges.listen((user) {
      debugPrint("UserState: Auth Changed -> ${user?.uid}");
      _user = user;
      if (user != null) {
        _subscribeToProfile(user.uid);
      } else {
        _profileData = {};
        _localOnboardingComplete = false; // Reset on logout
        notifyListeners();
      }
    });
  }

  void _subscribeToProfile(String uid) {
    _firestore.collection('users').doc(uid).snapshots().listen((snapshot) {
      if (snapshot.exists) {
        _profileData = snapshot.data() ?? {};
        _hydrateAvatarFromProfile();
      } else {
        _profileData = {};
      }
      notifyListeners();
    });
  }

  Future<bool> checkUsernameAvailability(String username) async {
    if (username.length < 3) return false;
    final doc = await _firestore.collection('usernames').doc(username.toLowerCase()).get();
    return !doc.exists;
  }

  Future<void> completeOnboarding({String? username}) async {
    if (_user == null) return;
    
    // Aggressive local update
    _localOnboardingComplete = true;
    _profileData['onboardingCompleted'] = true;
    
    final batch = _firestore.batch();
    
    // 1. Reserve Username if provided
    if (username != null) {
      final usernameDoc = _firestore.collection('usernames').doc(username.toLowerCase());
      batch.set(usernameDoc, {
        'uid': _user!.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });
      _profileData['username'] = username;
    }
    
    // 2. Update User Profile
    final userDoc = _firestore.collection('users').doc(_user!.uid);
    batch.set(userDoc, {
      'onboardingCompleted': true,
      if (username != null) 'username': username,
      'createdAt': FieldValue.serverTimestamp(),
      // Merge other fields if needed, but set is safer for specialized reservation
    }, SetOptions(merge: true));

    await batch.commit();
    notifyListeners();
  }

  Future<void> updateAvatar(AvatarConfig config) async {
     _avatarConfig = config;
     _profileData['avatarConfig'] = config.toMap();
     notifyListeners();
     
     if (_user != null) {
       await _firestore.collection('users').doc(_user!.uid).set({
         'avatarConfig': config.toMap(),
       }, SetOptions(merge: true));
     }
  }

  void _hydrateAvatarFromProfile() {
    if (_profileData.containsKey('avatarConfig')) {
      try {
        _avatarConfig = AvatarConfig.fromMap(_profileData['avatarConfig']);
      } catch (e) {
        debugPrint("Error parsing avatar config: $e");
      }
    }
  }
  
  Future<void> setIdentity({String? pronouns, String? username}) async {
    if (_user == null) return;
    await _firestore.collection('users').doc(_user!.uid).set({
      if (pronouns != null) 'pronouns': pronouns,
      if (username != null) 'username': username,
    }, SetOptions(merge: true));
  }

  Future<void> login(String email, String password) async {
    await _authRepo.signIn(email, password);
  }

  Future<void> signup(String email, String password) async {
    await _authRepo.signUp(email, password);
  }

  bool _isOffline = false;
  


  Future<void> loginAnonymously() async {
    await _authRepo.signInAnonymously();
  }
  
  void loginDevMode() {
    _isOffline = true;
    _profileData = {
      'displayName': 'Dev Chef',
      'onboardingCompleted': true,
      'avatarConfig': {'color': 'blue'}
    };
    notifyListeners();
  }

  Future<void> logout() async {
    if (_isOffline) {
       _isOffline = false;
       _profileData = {};
       notifyListeners();
       return;
    }
    await _authRepo.signOut();
  }
}
