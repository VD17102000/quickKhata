import 'package:hive/hive.dart';

part 'sale_model.g.dart';

@HiveType(typeId: 2)
class SaleItem {
  @HiveField(0)
  late String menuItemId;

  @HiveField(1)
  late String itemName;

  @HiveField(2)
  late double price;

  @HiveField(3)
  late int qty;

  @HiveField(4)
  late double total;

  SaleItem({
    required this.menuItemId,
    required this.itemName,
    required this.price,
    required this.qty,
    required this.total,
  });
}

@HiveType(typeId: 3)
class Sale extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late double totalAmount;

  @HiveField(2)
  late String paymentMethod;

  @HiveField(3)
  String? customerPhone;

  @HiveField(4)
  DateTime createdAt = DateTime.now();

  @HiveField(5)
  List<SaleItem> items = [];

  Sale({
    required this.id,
    required this.totalAmount,
    required this.paymentMethod,
    this.customerPhone,
    List<SaleItem>? items,
  }) : items = items ?? [];
}
