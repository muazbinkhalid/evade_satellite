import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const _bestKey = 'best_score';

  static Future<int> getBestScore() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_bestKey) ?? 0;
  }

  static Future<void> setBestScore(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_bestKey, value);
  }
}
