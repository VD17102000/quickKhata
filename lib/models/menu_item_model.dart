import 'package:isar/isar.dart';

part 'menu_item_model.g.dart';

@collection
class MenuItem {
  Id id = Isar.autoIncrement;

  late String name;
  late double price;
  String? category;
  late bool isActive;
  DateTime createdAt = DateTime.now();

  MenuItem({
    required this.name,
    required this.price,
    this.category,
    this.isActive = true,
  });
}
