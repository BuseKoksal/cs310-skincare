
import 'package:flutter/material.dart';

import '../models/skin_profile.dart';
import '../services/skin_profile_service.dart';

class SkinProfileProvider extends ChangeNotifier {
  final SkinProfileService _service = SkinProfileService();

  SkinProfile? _profile;
  bool _isLoading = false;
  bool _isSaving = false;
  String? _error;

  SkinProfile? get profile => _profile;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get error => _error;

  // Load profile from Firestore
  Future<void> loadProfile() async {
    _isLoading = true;
    _error = null;
    _profile = null;
    notifyListeners();

    try {
      _profile = await _service.loadProfile();
    } catch (e) {
      _error = 'Failed to load skin profile.';
      debugPrint('Profile loading error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Save profile to Firestore
  Future<bool> saveProfile(
      String skinType,
      List<String> concerns,
      ) async {
    if (_isSaving) return false;

    _isSaving = true;
    _error = null;
    notifyListeners();

    try {
      final newProfile = SkinProfile(
        skinType: skinType,
        concerns: List<String>.from(concerns),
      );

      await _service.saveProfile(newProfile);

      _profile = newProfile;

      return true;
    } catch (e) {
      _error = 'Failed to save skin profile.';
      debugPrint('Profile saving error: $e');

      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
