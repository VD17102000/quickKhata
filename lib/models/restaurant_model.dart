import 'package:isar/isar.dart';

part 'restaurant_model.g.dart';

@collection
class Restaurant {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String name;

  String? ownerName;
  String? phone;
  DateTime createdAt = DateTime.now();

  Restaurant({
    required this.name,
    this.ownerName,
    this.phone,
  });
}
