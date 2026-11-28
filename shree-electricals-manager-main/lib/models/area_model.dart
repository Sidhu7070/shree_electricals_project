import 'package:hive/hive.dart';
import 'material_item.dart';
import 'work_item.dart';

part 'area_model.g.dart';

@HiveType(typeId: 2)
class Area extends HiveObject {
  @HiveField(0) String areaName;
  @HiveField(1) List<MaterialItem>? materials;
  @HiveField(2) double? advanceAmount;
  @HiveField(3) List<WorkItem>? works;
  @HiveField(4) DateTime? workDate; // NEW: Area specific work date

  Area({
    required this.areaName,
    this.materials,
    this.works,
    this.advanceAmount = 0.0,
    this.workDate,
  });
}