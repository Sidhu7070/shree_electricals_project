import 'package:hive/hive.dart';
part 'work_item.g.dart';

@HiveType(typeId: 6)
class WorkItem extends HiveObject {
  @HiveField(0) String name;
  @HiveField(1) double quantity;
  @HiveField(2) double price;
  @HiveField(3) bool isSelected;

  WorkItem({
    required this.name,
    this.quantity = 0.0,
    this.price = 0.0,
    this.isSelected = false,
  });

  double get total => quantity * price;
}