import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../core/network/dio_client.dart';
import '../models/category_model.dart';

class CategoryProvider extends ChangeNotifier {
  List<CategoryModel> _categories = [];
  bool _isLoading = false;

  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;

  CategoryProvider() {
    fetchCategories();
  }

  static const List<CategoryModel> _defaultCategories = [
    CategoryModel(id: 1, name: 'Groceries'),
    CategoryModel(id: 2, name: 'Dining Out'),
    CategoryModel(id: 3, name: 'Transport'),
    CategoryModel(id: 4, name: 'Utilities'),
    CategoryModel(id: 5, name: 'Entertainment'),
    CategoryModel(id: 6, name: 'Health'),
  ];

  Future<void> fetchCategories() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await DioClient.instance.dio.get('categories/');
      if (response.statusCode == 200 && response.data != null) {
        final list = <CategoryModel>[];
        for (final item in response.data as List) {
          list.add(CategoryModel.fromJson(item as Map<String, dynamic>));
        }
        _categories = list.isNotEmpty ? list : [..._defaultCategories];
      }
    } on DioException catch (e) {
      debugPrint('Categories API info: $e. Using local categories.');
      if (_categories.isEmpty) {
        _categories = [..._defaultCategories];
      }
    } catch (e) {
      if (_categories.isEmpty) {
        _categories = [..._defaultCategories];
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<CategoryModel?> addCategory(String name) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) return null;

    try {
      final response = await DioClient.instance.dio.post(
        'categories/',
        data: {'name': cleanName},
      );

      if (response.statusCode == 201 && response.data != null) {
        final newCat = CategoryModel.fromJson(response.data as Map<String, dynamic>);
        _categories.add(newCat);
        notifyListeners();
        return newCat;
      }
    } on DioException catch (e) {
      debugPrint('Add category API info: $e. Adding locally.');
    } catch (_) {}

    // Fallback add
    final nextId = _categories.fold<int>(0, (max, c) => c.id > max ? c.id : max) + 1;
    final newCat = CategoryModel(id: nextId, name: cleanName);
    _categories.add(newCat);
    notifyListeners();
    return newCat;
  }

  Future<void> deleteCategory(int id) async {
    try {
      await DioClient.instance.dio.delete('categories/$id/');
    } on DioException catch (e) {
      debugPrint('Delete category API info: $e.');
    } catch (_) {}

    _categories.removeWhere((c) => c.id == id);
    notifyListeners();
  }
}
