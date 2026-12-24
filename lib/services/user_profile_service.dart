import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class UserProfileService extends ChangeNotifier {
  static const _kName = 'user_name';
  static const _kBirthMillis = 'user_birth_millis';
  static const _kIsMale = 'user_is_male';

  UserProfile _profile = const UserProfile();
  UserProfile get profile => _profile;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(_kName) ?? '';
    final millis = prefs.getInt(_kBirthMillis);
    final isMale = prefs.getBool(_kIsMale) ?? true;
    _profile = UserProfile(
      name: name,
      birthDate: millis != null ? DateTime.fromMillisecondsSinceEpoch(millis) : null,
      isMale: isMale,
    );
    notifyListeners();
  }

  Future<void> save(UserProfile next) async {
    _profile = next;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kName, next.name);
    if (next.birthDate != null) {
      await prefs.setInt(_kBirthMillis, next.birthDate!.millisecondsSinceEpoch);
    } else {
      await prefs.remove(_kBirthMillis);
    }
    await prefs.setBool(_kIsMale, next.isMale);
  }
}
