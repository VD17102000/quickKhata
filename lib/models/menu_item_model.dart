import 'package:hive/hive.dart';

part 'menu_item_model.g.dart';

@HiveType(typeId: 1)
class MenuItem extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late double price;

  @HiveField(3)
  String? category;

  @HiveField(4)
  bool isActive = true;

  @HiveField(5)
  DateTime createdAt = DateTime.now();

  MenuItem({
    required this.id,
    required this.name,
    required this.price,
    this.category,
    this.isActive = true,
  });
}
