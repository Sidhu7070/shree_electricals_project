import 'package:hive/hive.dart';
part 'customer.g.dart';

@HiveType(typeId: 0)
class WorkItem extends HiveObject {
  @HiveField(0) String description;
  @HiveField(1) double quantity;
  @HiveField(2) double price;
  WorkItem({required this.description, required this.quantity, required this.price});
  double get total => quantity * price;
}

@HiveType(typeId: 1)
class Customer extends HiveObject {
  @HiveField(0) String id;
  @HiveField(1) String name;
  @HiveField(2) String phone;
  @HiveField(3) String address;
  @HiveField(4) List<WorkItem> items;
  @HiveField(5) double advance;
  Customer({required this.id, required this.name, required this.phone, required this.address, required this.items, this.advance = 0.0});
}