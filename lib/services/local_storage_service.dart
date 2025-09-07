import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  Future<void> cacheRecommendations(List<Map<String, dynamic>> recs) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('recommendations', jsonEncode(recs));
  }

  Future<List<Map<String, dynamic>>> getCachedRecommendations() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('recommendations');
    if (data != null) {
      return List<Map<String, dynamic>>.from(jsonDecode(data));
    }
    return [];
  }

  Future<void> cacheEssentialData(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('essentialData', jsonEncode(data));
  }

  Future<Map<String, dynamic>> getCachedEssentialData() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('essentialData');
    if (data != null) {
      return Map<String, dynamic>.from(jsonDecode(data));
    }
    return {};
  }
}
