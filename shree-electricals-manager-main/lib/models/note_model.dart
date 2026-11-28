import 'package:hive/hive.dart';

part 'note_model.g.dart';

@HiveType(typeId: 5)
class AppNote extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  String content;

  @HiveField(2)
  DateTime createdAt;

  AppNote({
    required this.title,
    required this.content,
    required this.createdAt,
  });
}