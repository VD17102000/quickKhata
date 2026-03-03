import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/restaurant_model.dart';
import '../models/menu_item_model.dart';
import '../models/sale_model.dart';

class DatabaseService {
  static DatabaseService? _instance;

  DatabaseService._();

  static DatabaseService get instance {
    _instance ??= DatabaseService._();
    return _instance!;
  }

  static const _restaurantBox = 'restaurants';
  static const _menuBox = 'menu_items';
  static const _salesBox = 'sales';

  final _uuid = const Uuid();

  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(RestaurantAdapter());
    Hive.registerAdapter(MenuItemAdapter());
    Hive.registerAdapter(SaleItemAdapter());
    Hive.registerAdapter(SaleAdapter());
    await Hive.openBox<Restaurant>(_restaurantBox);
    await Hive.openBox<MenuItem>(_menuBox);
    await Hive.openBox<Sale>(_salesBox);
  }

  // ── Restaurant ──────────────────────────────────────────────────────────────

  Box<Restaurant> get _rBox => Hive.box<Restaurant>(_restaurantBox);

  Restaurant? getRestaurant() {
    return _rBox.values.isNotEmpty ? _rBox.values.first : null;
  }

  Future<void> saveRestaurant(Restaurant restaurant) async {
    if (_rBox.isEmpty) {
      await _rBox.add(restaurant);
    } else {
      final key = _rBox.keys.first;
      await _rBox.put(key, restaurant);
    }
  }

  // ── Menu Items ───────────────────────────────────────────────────────────────

  Box<MenuItem> get _mBox => Hive.box<MenuItem>(_menuBox);

  List<MenuItem> getMenuItems({bool activeOnly = false}) {
    final all = _mBox.values.toList();
    if (activeOnly) return all.where((i) => i.isActive).toList();
    return all;
  }

  Future<void> saveMenuItem(MenuItem item) async {
    if (_mBox.containsKey(item.id)) {
      await _mBox.put(item.id, item);
    } else {
      item.id = _uuid.v4();
      await _mBox.put(item.id, item);
    }
  }

  Future<void> deleteMenuItem(String id) async {
    await _mBox.delete(id);
  }

  // ── Sales ────────────────────────────────────────────────────────────────────

  Box<Sale> get _sBox => Hive.box<Sale>(_salesBox);

  Future<void> saveSale(Sale sale) async {
    sale.id = _uuid.v4();
    await _sBox.put(sale.id, sale);
  }

  List<Sale> getSalesByDateRange(DateTime from, DateTime to) {
    return _sBox.values.where((s) {
      return s.createdAt.isAfter(from.subtract(const Duration(seconds: 1))) &&
          s.createdAt.isBefore(to.add(const Duration(seconds: 1)));
    }).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  List<Sale> getTodaySales() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = DateTime(now.year, now.month, now.day, 23, 59, 59);
    return getSalesByDateRange(start, end);
  }

  Future<void> deleteSale(String id) async {
    await _sBox.delete(id);
  }
}
