import 'package:hive/hive.dart';

part 'restaurant_model.g.dart';

@HiveType(typeId: 0)
class Restaurant extends HiveObject {
  @HiveField(0)
  late String name;

  @HiveField(1)
  String? ownerName;

  @HiveField(2)
  String? phone;

  @HiveField(3)
  DateTime createdAt = DateTime.now();

  Restaurant({
    required this.name,
    this.ownerName,
    this.phone,
  });
}
