import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalProfileService {
  static const _profileKey = 'renter_profile';

  static Future<Map<String, dynamic>> fetchProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_profileKey);
    Map<String, dynamic> data = {};

    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        data = Map<String, dynamic>.from(decoded);
      }
    }

    if (data.isEmpty) {
      final user = FirebaseAuth.instance.currentUser;
      data = {
        'id': user?.uid ?? '',
        'name': user?.displayName ?? 'Guest',
        'email': user?.email ?? '',
        'phone': '',
        'address': '',
        'bio': '',
        'gender': 'Lalaki',
        'birthdate': null,
        'avatar_url': user?.photoURL ?? '',
        'is_verified': false,
        'notifications_enabled': true,
        'dark_mode_enabled': false,
      };
      await prefs.setString(_profileKey, jsonEncode(data));
    }

    return data;
  }

  static Future<bool> saveProfile(Map<String, dynamic> updates) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final current = await fetchProfile();
      current.addAll(updates);
      await prefs.setString(_profileKey, jsonEncode(current));
      return true;
    } catch (_) {
      return false;
    }
  }
}
