import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/category_model.dart';

class CategoryService {
  static const String _boxName = 'categories';

  Future<Box<CategoryModel>> get _box async =>
      await Hive.openBox<CategoryModel>(_boxName);

  Future<void> _ensureDefaults() async {
    final box = await _box;
    if (box.isEmpty) {
      final defaults = [
        CategoryModel(id: 'cat_1', name: 'Grocery', iconCodePoint: Icons.shopping_cart.codePoint, sortOrder: 0),
        CategoryModel(id: 'cat_2', name: 'Food', iconCodePoint: Icons.restaurant.codePoint, sortOrder: 1),
        CategoryModel(id: 'cat_3', name: 'Transport', iconCodePoint: Icons.directions_car.codePoint, sortOrder: 2),
        CategoryModel(id: 'cat_4', name: 'Medicine', iconCodePoint: Icons.medical_services.codePoint, sortOrder: 3),
        CategoryModel(id: 'cat_5', name: 'Bills', iconCodePoint: Icons.receipt_long.codePoint, sortOrder: 4),
        CategoryModel(id: 'cat_6', name: 'Shopping', iconCodePoint: Icons.shopping_bag.codePoint, sortOrder: 5),
        CategoryModel(id: 'cat_7', name: 'Other', iconCodePoint: Icons.category.codePoint, sortOrder: 6),
      ];
      for (final c in defaults) {
        await box.put(c.id, c);
      }
    }
  }

  Future<List<CategoryModel>> getAll() async {
    await _ensureDefaults();
    final box = await _box;
    final list = box.values.toList();
    list.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return list;
  }

  Future<void> add(CategoryModel category) async {
    final box = await _box;
    await box.put(category.id, category);
  }

  Future<void> update(CategoryModel category) async {
    final box = await _box;
    await box.put(category.id, category);
  }

  Future<void> delete(String id) async {
    final box = await _box;
    await box.delete(id);
  }

  Future<CategoryModel?> getById(String id) async {
    final box = await _box;
    return box.get(id);
  }

  Stream<List<CategoryModel>> watchCategories() async* {
    await _ensureDefaults();
    final box = await _box;
    yield box.values.toList()..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    await for (final _ in box.watch()) {
      yield box.values.toList()..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    }
  }
}
