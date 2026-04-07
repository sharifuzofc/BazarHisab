import 'dart:async';
import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../services/category_service.dart';

class CategoryProvider extends ChangeNotifier {
  final CategoryService _service = CategoryService();
  List<CategoryModel> _categories = [];
  StreamSubscription? _sub;

  List<CategoryModel> get categories => _categories;

  List<String> get categoryNames => _categories.map((c) => c.name).toList();

  CategoryProvider() {
    load();
    _sub = _service.watchCategories().listen((list) {
      _categories = list;
      notifyListeners();
    });
  }

  Future<void> load() async {
    _categories = await _service.getAll();
    notifyListeners();
  }

  Future<void> addCategory(CategoryModel category) async {
    await _service.add(category);
  }

  Future<void> updateCategory(CategoryModel category) async {
    await _service.update(category);
  }

  Future<void> deleteCategory(String id) async {
    await _service.delete(id);
  }

  CategoryModel? getByName(String name) {
    try {
      return _categories.firstWhere((c) => c.name == name);
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
