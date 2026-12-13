import 'package:shared_preferences/shared_preferences.dart';

/// Key-value persistence abstraction for storing local game progress.
abstract class LocalStorageService {
  /// Reads the stored string for [key], or `null` if absent.
  Future<String?> readString(String key);

  /// Persists [value] under [key].
  Future<void> writeString(String key, String value);

  /// Deletes all stored entries managed by this service.
  Future<void> clear();
}

/// [LocalStorageService] backed by Android-safe [SharedPreferencesAsync].
class SharedPreferencesStorageService implements LocalStorageService {
  /// Creates a storage service using an optional [preferences] instance.
  SharedPreferencesStorageService({SharedPreferencesAsync? preferences})
      : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;

  @override
  Future<String?> readString(String key) => _preferences.getString(key);

  @override
  Future<void> writeString(String key, String value) =>
      _preferences.setString(key, value);

  @override
  Future<void> clear() => _preferences.clear();
}
