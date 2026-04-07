import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

part 'category_model.g.dart';

@HiveType(typeId: 1)
class CategoryModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  int iconCodePoint;

  @HiveField(3)
  int sortOrder;

  @HiveField(4)
  int? colorValue;

  CategoryModel({
    required this.id,
    required this.name,
    required this.iconCodePoint,
    this.sortOrder = 0,
    this.colorValue,
  });

  IconData get iconData => IconData(iconCodePoint, fontFamily: 'MaterialIcons');

  Color get color => colorValue != null
      ? Color(colorValue!)
      : const Color(0xFF0D9488);
}
