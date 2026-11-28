import 'package:hive/hive.dart';
part 'estimation_item.g.dart';

@HiveType(typeId: 1)
class EstimationItem extends HiveObject {
  @HiveField(0) String itemName;
  @HiveField(1) double quantity;
  @HiveField(2) double rate;
  EstimationItem({required this.itemName, required this.quantity, required this.rate});
  double get total => quantity * rate;
}