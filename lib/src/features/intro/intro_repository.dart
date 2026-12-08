import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/storage/shared_preferences_provider.dart';

class IntroRepository {
  const IntroRepository(this._preferences);

  static const _firstNameKey = 'intro.completedFirstName';

  final SharedPreferences _preferences;

  // an empty name still means the intro was completed or skipped
  bool get isComplete => _preferences.containsKey(_firstNameKey);

  Future<bool> complete({required String firstName}) {
    return _preferences.setString(_firstNameKey, firstName.trim());
  }
}

final introRepositoryProvider = Provider<IntroRepository>(
  (ref) => IntroRepository(ref.watch(sharedPreferencesProvider)),
);
