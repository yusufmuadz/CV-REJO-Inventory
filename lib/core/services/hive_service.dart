import 'package:get/get.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

class HiveService extends GetxService {
  static const String appBoxName = 'app_box';
  static const String cacheBoxName = 'cache_box';
  static const String transactionBoxName = 'transaction_box';

  late Box<dynamic> _appBox;
  late Box<dynamic> _cacheBox;
  late Box<dynamic> _transactionBox;

  /// Initialize Hive and open all boxes.
  Future<HiveService> init() async {
    await Hive.initFlutter();

    _appBox = await Hive.openBox<dynamic>(appBoxName);
    _cacheBox = await Hive.openBox<dynamic>(cacheBoxName);
    _transactionBox = await Hive.openBox<dynamic>(transactionBoxName);

    return this;
  }

  // =========================
  // APP STORAGE
  // =========================

  Future<void> saveApp(String key, dynamic value) async {
    await _appBox.put(key, value);
  }

  dynamic getApp(String key, {dynamic defaultValue}) {
    return _appBox.get(key, defaultValue: defaultValue);
  }

  Future<void> deleteApp(String key) async {
    await _appBox.delete(key);
  }

  // =========================
  // CACHE STORAGE
  // =========================

  Future<void> saveCache(String key, dynamic value) async {
    await _cacheBox.put(key, value);
  }

  dynamic getCache(String key, {dynamic defaultValue}) {
    return _cacheBox.get(key, defaultValue: defaultValue);
  }

  Future<void> deleteCache(String key) async {
    await _cacheBox.delete(key);
  }

  // =========================
  // TRANSACTION STORAGE
  // =========================

  Future<void> saveTransaction(String key, dynamic value) async {
    await _transactionBox.put(key, value);
  }

  dynamic getTransaction(String key, {dynamic defaultValue}) {
    return _transactionBox.get(key, defaultValue: defaultValue);
  }

  Future<void> deleteTransaction(String key) async {
    await _transactionBox.delete(key);
  }

  // =========================
  // GENERAL
  // =========================

  Future<void> clearCache() async {
    await _cacheBox.clear();
  }

  Future<void> clearTransactions() async {
    await _transactionBox.clear();
  }

  Future<void> clearAll() async {
    await Future.wait([
      _appBox.clear(),
      _cacheBox.clear(),
      _transactionBox.clear(),
    ]);
  }

  bool get isInitialized =>
      _appBox.isOpen && _cacheBox.isOpen && _transactionBox.isOpen;
}
