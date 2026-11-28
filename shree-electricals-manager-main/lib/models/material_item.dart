import 'package:hive/hive.dart';
part 'material_item.g.dart';

@HiveType(typeId: 3)
class MaterialItem extends HiveObject {
  @HiveField(0) String name;
  @HiveField(1) double quantity;
  @HiveField(2) bool isSelected;

  MaterialItem({
    required this.name,
    this.quantity = 0.0,
    this.isSelected = false,
  });
}