import 'package:shared_preferences/shared_preferences.dart';
import '../models/birthday.dart';

class BirthdayStorage {
  static const _key = 'birthdays';

  Future<List<Birthday>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = prefs.getString(_key);
    if (encoded == null) return [];
    return Birthday.decode(encoded);
  }

  Future<void> save(List<Birthday> birthdays) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, Birthday.encode(birthdays));
  }
}
