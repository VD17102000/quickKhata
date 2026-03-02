import 'package:isar/isar.dart';

part 'sale_model.g.dart';

@collection
class Sale {
  Id id = Isar.autoIncrement;

  late double totalAmount;
  late String paymentMethod;
  String? customerPhone;
  DateTime createdAt = DateTime.now();

  final saleItems = IsarLinks<SaleItem>();

  Sale({
    required this.totalAmount,
    required this.paymentMethod,
    this.customerPhone,
  });
}

@collection
class SaleItem {
  Id id = Isar.autoIncrement;

  late int saleId;
  late int menuItemId;
  late String itemName;
  late double price;
  late int qty;
  late double total;

  @Backlink(to: 'saleItems')
  final sale = IsarLink<Sale>();

  SaleItem({
    required this.saleId,
    required this.menuItemId,
    required this.itemName,
    required this.price,
    required this.qty,
    required this.total,
  });
}
