import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cookie_bookie/features/auth/repositories/auth_repository.dart';

class UserState extends ChangeNotifier {
  final AuthRepository _authRepo;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  User? _user;
  User? get currentUser => _user;
  Map<String, dynamic> _profileData = {};
  
  bool get isLoggedIn => _user != null;
  // If no 'completedOnboarding' flag in profile, assume first run/onboarding needed
  bool get isFirstRun => isLoggedIn && (_profileData['onboardingCompleted'] != true);
  
  Map<String, dynamic> get avatarConfig => _profileData['avatarConfig'] ?? {};
  String? get pronouns => _profileData['pronouns'];
  String? get displayName => _profileData['displayName']; // Add this to UserState

  UserState(this._authRepo) {
    _authRepo.authStateChanges.listen((user) {
      _user = user;
      if (user != null) {
        _subscribeToProfile(user.uid);
      } else {
        _profileData = {};
        notifyListeners();
      }
    });
  }

  void _subscribeToProfile(String uid) {
    _firestore.collection('users').doc(uid).snapshots().listen((snapshot) {
      if (snapshot.exists) {
        _profileData = snapshot.data() ?? {};
      } else {
        _profileData = {};
      }
      notifyListeners();
    });
  }

  Future<void> completeOnboarding() async {
    if (_user == null) return;
    
    await _firestore.collection('users').doc(_user!.uid).set({
      'onboardingCompleted': true,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> setAvatarConfig(Map<String, dynamic> config) async {
      await updateAvatar(config);
  }

  Future<void> updateAvatar(Map<String, dynamic> avatar) async {
     if (_user == null) return;
     await _firestore.collection('users').doc(_user!.uid).set({
       'avatarConfig': avatar
     }, SetOptions(merge: true));
  }
  
  Future<void> setIdentity({String? pronouns}) async {
    if (_user == null) return;
    await _firestore.collection('users').doc(_user!.uid).set({
      'pronouns': pronouns,
    }, SetOptions(merge: true));
  }

  Future<void> login(String email, String password) async {
    await _authRepo.signIn(email, password);
  }

  Future<void> signup(String email, String password) async {
    await _authRepo.signUp(email, password);
  }

  Future<void> logout() async {
    await _authRepo.signOut();
  }
}
