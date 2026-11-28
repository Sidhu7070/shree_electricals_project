import 'package:hive/hive.dart';
import 'area_model.dart';
part 'project_model.g.dart';

@HiveType(typeId: 0)
class Project extends HiveObject {
  @HiveField(0) String customerName;
  @HiveField(1) String phoneNumber;
  @HiveField(2) DateTime createdAt;
  @HiveField(3) double advanceAmount;
  @HiveField(4) String location; // NEW: Added Location
  @HiveField(5) HiveList<Area>? materialAreas; // For Material List
  @HiveField(6) HiveList<Area>? workAreas; // For Work Bill

  Project({
    required this.customerName,
    required this.phoneNumber,
    required this.location,
    required this.createdAt,
    this.materialAreas,
    this.workAreas,
    this.advanceAmount = 0
  });
}