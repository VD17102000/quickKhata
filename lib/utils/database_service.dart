import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/restaurant_model.dart';
import '../models/menu_item_model.dart';
import '../models/sale_model.dart';

class DatabaseService {
  static DatabaseService? _instance;
  static Isar? _isar;

  DatabaseService._();

  static DatabaseService get instance {
    _instance ??= DatabaseService._();
    return _instance!;
  }

  Isar get isar => _isar!;

  Future<void> init() async {
    if (_isar != null) return;
    final dir = await getApplicationDocumentsDirectory();
    _isar = await Isar.open(
      [RestaurantSchema, MenuItemSchema, SaleSchema, SaleItemSchema],
      directory: dir.path,
    );
  }

  // Restaurant
  Future<Restaurant?> getRestaurant() async {
    return await isar.restaurants.where().findFirst();
  }

  Future<void> saveRestaurant(Restaurant restaurant) async {
    await isar.writeTxn(() async {
      await isar.restaurants.put(restaurant);
    });
  }

  // Menu Items
  Future<List<MenuItem>> getMenuItems({bool activeOnly = false}) async {
    if (activeOnly) {
      return await isar.menuItems.filter().isActiveEqualTo(true).findAll();
    }
    return await isar.menuItems.where().findAll();
  }

  Future<void> saveMenuItem(MenuItem item) async {
    await isar.writeTxn(() async {
      await isar.menuItems.put(item);
    });
  }

  Future<void> deleteMenuItem(int id) async {
    await isar.writeTxn(() async {
      await isar.menuItems.delete(id);
    });
  }

  // Sales
  Future<void> saveSale(Sale sale, List<SaleItem> items) async {
    await isar.writeTxn(() async {
      final saleId = await isar.sales.put(sale);
      sale.id = saleId;
      for (var item in items) {
        item.saleId = saleId;
        await isar.saleItems.put(item);
        sale.saleItems.add(item);
      }
      await sale.saleItems.save();
    });
  }

  Future<List<Sale>> getSalesByDateRange(DateTime from, DateTime to) async {
    return await isar.sales
        .filter()
        .createdAtBetween(from, to)
        .sortByCreatedAtDesc()
        .findAll();
  }

  Future<List<Sale>> getTodaySales() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);
    return await getSalesByDateRange(startOfDay, endOfDay);
  }

  Future<List<SaleItem>> getSaleItems(int saleId) async {
    return await isar.saleItems.filter().saleIdEqualTo(saleId).findAll();
  }

  Future<void> deleteSale(int id) async {
    await isar.writeTxn(() async {
      await isar.saleItems.filter().saleIdEqualTo(id).deleteAll();
      await isar.sales.delete(id);
    });
  }
}
