import 'package:get/get.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

class HiveService extends GetxService {
  static const String _boxName = 'app_storage';

  late Box<dynamic> _box;

  /// Initialize Hive
  Future<HiveService> init() async {
    await Hive.initFlutter();

    _box = await Hive.openBox<dynamic>(_boxName);

    return this;
  }

  /// Check initialization
  bool get isInitialized => _box.isOpen;

  /// Save or update data
  Future<void> write<T>(String key, T value) async {
    _checkInitialized();
    await _box.put(key, value);
  }

  /// Read data
  T? read<T>(String key, {T? defaultValue}) {
    _checkInitialized();

    final value = _box.get(key, defaultValue: defaultValue);

    if (value == null) return null;

    if (value is T) return value;

    throw TypeError();
  }

  /// Check whether key exists
  bool contains(String key) {
    _checkInitialized();
    return _box.containsKey(key);
  }

  /// Delete data by key
  Future<void> delete(String key) async {
    _checkInitialized();
    await _box.delete(key);
  }

  /// Delete all data
  Future<void> clear() async {
    _checkInitialized();
    await _box.clear();
  }

  /// Get all keys
  List<dynamic> get keys {
    _checkInitialized();
    return _box.keys.toList();
  }

  /// Get all values
  List<dynamic> get values {
    _checkInitialized();
    return _box.values.toList();
  }

  /// Get total data
  int get length {
    _checkInitialized();
    return _box.length;
  }

  /// Close Hive
  Future<void> close() async {
    if (_box.isOpen) {
      await _box.close();
    }
  }

  void _checkInitialized() {
    if (!isInitialized) {
      throw StateError('HiveService belum diinisialisasi.');
    }
  }
}
