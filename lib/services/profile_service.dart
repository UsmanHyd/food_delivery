import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/user_profile.dart';

class ProfileService extends ChangeNotifier {
  static final ProfileService _instance = ProfileService._internal();
  factory ProfileService() => _instance;
  ProfileService._internal() {
    // Listen to auth state changes
    _auth.authStateChanges().listen((User? user) {
      print('ProfileService: Auth state changed, user: $user');
      if (user == null) {
        // User signed out, clear profile
        clearProfile();
      } else {
        // User signed in, load profile
        loadProfile();
      }
    });
  }

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  UserProfile? _currentProfile;
  bool _isLoading = false;
  String? _error;

  UserProfile? get currentProfile => _currentProfile;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasProfile => _currentProfile != null;
  bool get isProfileComplete => _currentProfile?.isProfileComplete ?? false;

  Future<void> loadProfile() async {
    print('ProfileService: loadProfile called');
    final user = _auth.currentUser;
    print('ProfileService: Current user: $user');
    if (user == null) {
      print('ProfileService: No authenticated user');
      _currentProfile = null;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('ProfileService: Loading profile for UID: ${user.uid}');
      final doc = await _db.collection('user_profiles').doc(user.uid).get();

      if (doc.exists) {
        print('ProfileService: Profile document exists');
        final data = doc.data()!;
        print('ProfileService: Profile data: $data');
        _currentProfile = UserProfile.fromMap(data);
        print('ProfileService: Loaded profile: $_currentProfile');
      } else {
        print(
          'ProfileService: No profile document found, creating basic profile',
        );
        // Create a basic profile from auth data
        _currentProfile = UserProfile(
          uid: user.uid,
          name: user.displayName ?? user.email?.split('@')[0] ?? 'User',
          email: user.email ?? '',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          isProfileComplete: false,
        );
        print('ProfileService: Created basic profile: $_currentProfile');
      }
    } catch (e) {
      print('ProfileService: Error loading profile: $e');
      _error = 'Failed to load profile: $e';
      if (kDebugMode) {
        print('ProfileService Error: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
      print('ProfileService: Profile loading completed');
    }
  }

  Future<bool> createOrUpdateProfile(UserProfile profile) async {
    print('ProfileService: createOrUpdateProfile called');
    final user = _auth.currentUser;
    if (user == null) {
      print('ProfileService: No authenticated user');
      return false;
    }

    print('ProfileService: User UID: ${user.uid}');
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedProfile = profile.copyWith(
        uid: user.uid,
        updatedAt: DateTime.now(),
        isProfileComplete: _checkProfileCompleteness(profile),
      );

      print('ProfileService: Saving profile to Firestore...');
      print('ProfileService: Profile data: ${updatedProfile.toMap()}');

      await _db
          .collection('user_profiles')
          .doc(user.uid)
          .set(updatedProfile.toMap(), SetOptions(merge: true));

      print('ProfileService: Profile saved successfully');
      _currentProfile = updatedProfile;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      print('ProfileService: Error saving profile: $e');
      _error = 'Failed to save profile: $e';
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        print('ProfileService Save Error: $e');
      }
      return false;
    }
  }

  Future<bool> updateProfile({
    String? name,
    String? phone,
    String? address,
    String? city,
    String? state,
    String? postalCode,
    String? profileImageUrl,
  }) async {
    print('ProfileService: updateProfile called');
    print('Current profile: $_currentProfile');

    if (_currentProfile == null) {
      print('ProfileService: No current profile, creating new one');
      // Create a new profile if none exists
      final user = _auth.currentUser;
      if (user == null) {
        print('ProfileService: No authenticated user');
        return false;
      }

      _currentProfile = UserProfile(
        uid: user.uid,
        name: name ?? '',
        email: user.email ?? '',
        phone: phone,
        address: address,
        city: city,
        state: state,
        postalCode: postalCode,
        profileImageUrl: profileImageUrl,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        isProfileComplete: false,
      );
    } else {
      _currentProfile = _currentProfile!.copyWith(
        name: name,
        phone: phone,
        address: address,
        city: city,
        state: state,
        postalCode: postalCode,
        profileImageUrl: profileImageUrl,
      );
    }

    print('ProfileService: Updated profile: $_currentProfile');
    return await createOrUpdateProfile(_currentProfile!);
  }

  bool _checkProfileCompleteness(UserProfile profile) {
    return profile.hasBasicInfo &&
        profile.hasContactInfo &&
        profile.hasAddressInfo;
  }

  Future<void> clearProfile() async {
    print('ProfileService: Clearing profile');
    _currentProfile = null;
    _isLoading = false;
    _error = null;
    notifyListeners();
  }

  Future<void> resetAndLoadProfile() async {
    print('ProfileService: Resetting and loading profile');
    await clearProfile();
    await loadProfile();
  }

  Future<bool> deleteProfile() async {
    final user = _auth.currentUser;
    if (user == null) return false;

    try {
      await _db.collection('user_profiles').doc(user.uid).delete();
      await clearProfile();
      return true;
    } catch (e) {
      _error = 'Failed to delete profile: $e';
      notifyListeners();
      return false;
    }
  }
}
