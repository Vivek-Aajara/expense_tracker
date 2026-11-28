import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../core/network/dio_client.dart';
import '../models/category_model.dart';

class CategoryProvider extends ChangeNotifier {
  List<CategoryModel> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchCategories() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await DioClient.instance.dio.get('categories/');
      if (response.statusCode == 200 && response.data != null) {
        final body = response.data;
        final items = body is List ? body : (body['results'] as List? ?? []);
        final list = <CategoryModel>[];
        for (final item in items) {
          list.add(CategoryModel.fromJson(item as Map<String, dynamic>));
        }
        _categories = list;
      }
    } on DioException catch (e) {
      debugPrint('Categories API info: $e');
      _errorMessage = 'Could not load categories.';
    } catch (e) {
      _errorMessage = 'Could not load categories.';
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
        final newCat =
            CategoryModel.fromJson(response.data as Map<String, dynamic>);
        _categories.add(newCat);
        notifyListeners();
        return newCat;
      }
    } on DioException catch (e) {
      debugPrint('Add category API info: $e');
      _errorMessage = 'Could not add this category.';
      notifyListeners();
    } catch (_) {}
    return null;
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
