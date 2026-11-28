import 'package:hive/hive.dart';

part 'bill_model.g.dart';

@HiveType(typeId: 4)
class SavedBill extends HiveObject {
  @HiveField(0)
  String customerName;

  @HiveField(1)
  String fileName;

  @HiveField(2)
  String filePath;

  @HiveField(3)
  DateTime generatedAt;

  @HiveField(4)
  double totalAmount;

  SavedBill({
    required this.customerName,
    required this.fileName,
    required this.filePath,
    required this.generatedAt,
    required this.totalAmount,
  });
}