import 'package:hive/hive.dart';

part 'goat_model.g.dart';

@HiveType(typeId: 0)
class GoatModel extends HiveObject {
  @HiveField(0)
  String id;
  
  @HiveField(1)
  String tag;
  
  @HiveField(2)
  String name;
  
  @HiveField(3)
  String gender;
  
  @HiveField(4)
  double weight;
  
  @HiveField(5)
  DateTime birthDate;
  
  @HiveField(6)
  DateTime? matingDate;
  
  @HiveField(7)
  DateTime? lastDeworming;
  
  @HiveField(8)
  DateTime? createdAt;
  
  @HiveField(9)
  DateTime? updatedAt;
  
  @HiveField(10)
  List<Map<String, dynamic>>? weightHistory;
  
  @HiveField(11)
  String? photoPath;

  GoatModel({
    required this.id,
    required this.tag,
    required this.name,
    required this.gender,
    required this.weight,
    required this.birthDate,
    this.matingDate,
    this.lastDeworming,
    this.createdAt,
    this.updatedAt,
    this.weightHistory,
    this.photoPath,
  });
}