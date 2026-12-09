
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/skin_profile.dart';
import '../services/skin_profile_service.dart';

class SkinProfileProvider extends ChangeNotifier {
  final SkinProfileService _service = SkinProfileService();

  String? _uid;
  int _sessionVersion = 0;

  SkinProfile? _profile;
  bool _isLoading = false;
  bool _isSaving = false;
  String? _error;

  SkinProfile? get profile => _profile;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get error => _error;


  void updateUser(String? uid) {
    if (_uid == uid) return;

    _uid = uid;
    _sessionVersion++;

    _profile = null;
    _isLoading = false;
    _isSaving = false;
    _error = null;

    notifyListeners();
  }

  bool _isCurrentSession(int version) {
    return version == _sessionVersion &&
        _uid != null &&
        FirebaseAuth.instance.currentUser?.uid == _uid;
  }

  // LOAD PROFILE FROM FIRESTORE
  Future<void> loadProfile() async {
    final version = _sessionVersion;

    if (!_isCurrentSession(version)) return;
    if (_isLoading || _isSaving) return;

    _isLoading = true;
    _error = null;
    _profile = null;

    notifyListeners();

    try {
      final profile = await _service.loadProfile();

      if (!_isCurrentSession(version)) return;

      _profile = profile;
    } catch (e) {
      if (!_isCurrentSession(version)) return;

      _error = 'Failed to load skin profile.';
      debugPrint('Profile loading error: $e');
    } finally {
      if (_isCurrentSession(version)) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }


  Future<bool> saveProfile(
      String skinType,
      List<String> concerns,
      ) async {
    final version = _sessionVersion;

    if (!_isCurrentSession(version)) return false;
    if (_isSaving || _isLoading) return false;

    _isSaving = true;
    _error = null;

    notifyListeners();

    try {
      final newProfile = SkinProfile(
        skinType: skinType,
        concerns: List<String>.from(concerns),
      );

      await _service.saveProfile(newProfile);

      if (!_isCurrentSession(version)) return false;

      _profile = newProfile;

      return true;
    } catch (e) {
      if (!_isCurrentSession(version)) return false;

      _error = 'Failed to save skin profile.';
      debugPrint('Profile saving error: $e');

      return false;
    } finally {
      if (_isCurrentSession(version)) {
        _isSaving = false;
        notifyListeners();
      }
    }
  }
}
