import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/network/dio_client.dart';
import '../models/expense_model.dart';
import '../models/summary_model.dart';

class ExpenseProvider extends ChangeNotifier {
  List<ExpenseModel> _expenses = [];
  ExpenseSummaryModel? _summary;
  bool _isLoading = false;

  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  String _searchQuery = '';
  String _selectedPreset = 'All Month'; // 'All Month', 'Last 7 Days', 'High Spend'
  int? _selectedCategoryId;
  String _ordering = '-date'; // '-date', 'date', '-amount', 'amount'
  double _monthlyBudget = 25000.0;

  List<ExpenseModel> get expenses => _expenses;
  ExpenseSummaryModel? get summary => _summary;
  bool get isLoading => _isLoading;
  DateTime get selectedMonth => _selectedMonth;
  String get searchQuery => _searchQuery;
  String get selectedPreset => _selectedPreset;
  int? get selectedCategoryId => _selectedCategoryId;
  String get ordering => _ordering;
  double get monthlyBudget => _monthlyBudget;

  ExpenseProvider() {
    _loadBudget();
    _initMockData();
    fetchData();
  }

  static const _budgetPrefKey = 'user_monthly_budget';

  Future<void> _loadBudget() async {
    final prefs = await SharedPreferences.getInstance();
    _monthlyBudget = prefs.getDouble(_budgetPrefKey) ?? 25000.0;
    notifyListeners();
  }

  Future<void> setMonthlyBudget(double amount) async {
    _monthlyBudget = amount < 0 ? 0 : amount;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_budgetPrefKey, _monthlyBudget);
    notifyListeners();
  }

  void _initMockData() {
    final now = DateTime.now();
    _expenses = [
      ExpenseModel(
        id: 1,
        title: 'Weekly Organic Groceries',
        amount: 2450.0,
        date: now.subtract(const Duration(hours: 4)),
        categoryId: 1,
        categoryName: 'Groceries',
        note: 'Supermarket restock',
      ),
      ExpenseModel(
        id: 2,
        title: 'Italian Fine Dining',
        amount: 1850.0,
        date: now.subtract(const Duration(days: 1)),
        categoryId: 2,
        categoryName: 'Dining Out',
        note: 'Dinner with team',
      ),
      ExpenseModel(
        id: 3,
        title: 'Fuel & Highway Toll',
        amount: 1200.0,
        date: now.subtract(const Duration(days: 2)),
        categoryId: 3,
        categoryName: 'Transport',
        note: 'Weekend trip',
      ),
      ExpenseModel(
        id: 4,
        title: 'High-speed Fiber Broadband',
        amount: 999.0,
        date: now.subtract(const Duration(days: 4)),
        categoryId: 4,
        categoryName: 'Utilities',
        note: 'Monthly subscription',
      ),
      ExpenseModel(
        id: 5,
        title: 'Cinema IMAX Tickets',
        amount: 850.0,
        date: now.subtract(const Duration(days: 6)),
        categoryId: 5,
        categoryName: 'Entertainment',
        note: 'Sci-fi movie premier',
      ),
      ExpenseModel(
        id: 6,
        title: 'Pharmacy & Supplements',
        amount: 1420.0,
        date: now.subtract(const Duration(days: 8)),
        categoryId: 6,
        categoryName: 'Health',
        note: 'Multivitamins & medicines',
      ),
    ];
    _recalculateSummary();
  }

  List<ExpenseModel> get filteredExpenses {
    var list = [..._expenses];

    // Search query filter
    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.trim().toLowerCase();
      list = list.where((e) =>
          e.title.toLowerCase().contains(q) ||
          e.categoryName.toLowerCase().contains(q) ||
          e.note.toLowerCase().contains(q)).toList();
    }

    // Category filter
    if (_selectedCategoryId != null) {
      list = list.where((e) => e.categoryId == _selectedCategoryId).toList();
    }

    // Preset filter
    if (_selectedPreset == 'Last 7 Days') {
      final cutoff = DateTime.now().subtract(const Duration(days: 7));
      list = list.where((e) => e.date.isAfter(cutoff)).toList();
    } else if (_selectedPreset == 'High Spend (> ₹1,000)') {
      list = list.where((e) => e.amount >= 1000).toList();
    } else {
      // All Month
      list = list.where((e) =>
          e.date.year == _selectedMonth.year &&
          e.date.month == _selectedMonth.month).toList();
    }

    // Ordering
    list.sort((a, b) {
      switch (_ordering) {
        case 'date':
          return a.date.compareTo(b.date);
        case '-amount':
          return b.amount.compareTo(a.amount);
        case 'amount':
          return a.amount.compareTo(b.amount);
        case '-date':
        default:
          return b.date.compareTo(a.date);
      }
    });

    return list;
  }

  double get filteredTotalSum =>
      filteredExpenses.fold(0.0, (sum, item) => sum + item.amount);

  void _recalculateSummary() {
    final monthStr = '${_selectedMonth.year}-${_selectedMonth.month.toString().padLeft(2, '0')}';
    final monthExpenses = _expenses.where((e) =>
        e.date.year == _selectedMonth.year &&
        e.date.month == _selectedMonth.month).toList();

    final total = monthExpenses.fold(0.0, (sum, e) => sum + e.amount);

    final catMap = <String, Map<String, dynamic>>{};
    for (final e in monthExpenses) {
      if (!catMap.containsKey(e.categoryName)) {
        catMap[e.categoryName] = {'total': 0.0, 'count': 0};
      }
      catMap[e.categoryName]!['total'] =
          (catMap[e.categoryName]!['total'] as double) + e.amount;
      catMap[e.categoryName]!['count'] =
          (catMap[e.categoryName]!['count'] as int) + 1;
    }

    final byCat = catMap.entries.map((entry) {
      return CategorySummary(
        category: entry.key,
        total: entry.value['total'] as double,
        count: entry.value['count'] as int,
      );
    }).toList();

    byCat.sort((a, b) => b.total.compareTo(a.total));

    _summary = ExpenseSummaryModel(
      month: monthStr,
      total: total,
      count: monthExpenses.length,
      byCategory: byCat,
    );
  }

  Future<void> fetchData() async {
    _isLoading = true;
    notifyListeners();

    final monthStr = '${_selectedMonth.year}-${_selectedMonth.month.toString().padLeft(2, '0')}';

    try {
      final summaryRes = await DioClient.instance.dio.get(
        'expenses/summary/',
        queryParameters: {'month': monthStr},
      );

      if (summaryRes.statusCode == 200 && summaryRes.data != null) {
        _summary = ExpenseSummaryModel.fromJson(summaryRes.data as Map<String, dynamic>);
      }

      final listRes = await DioClient.instance.dio.get(
        'expenses/',
        queryParameters: {
          'ordering': _ordering,
          if (_selectedCategoryId != null) 'category': _selectedCategoryId,
          if (_searchQuery.isNotEmpty) 'search': _searchQuery,
        },
      );

      if (listRes.statusCode == 200 && listRes.data != null) {
        final listData = listRes.data is List
            ? listRes.data as List
            : (listRes.data['results'] as List? ?? []);

        _expenses = listData
            .map((item) => ExpenseModel.fromJson(item as Map<String, dynamic>))
            .toList();
      }
    } on DioException catch (e) {
      debugPrint('Expense API info: $e. Operating with local data.');
      _recalculateSummary();
    } catch (_) {
      _recalculateSummary();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addExpense(ExpenseModel expense) async {
    try {
      final response = await DioClient.instance.dio.post(
        'expenses/',
        data: expense.toJson(),
      );

      if (response.statusCode == 201 && response.data != null) {
        final created = ExpenseModel.fromJson(response.data as Map<String, dynamic>);
        _expenses.insert(0, created);
        _recalculateSummary();
        notifyListeners();
        return true;
      }
    } on DioException catch (e) {
      debugPrint('Add expense API info: $e. Adding locally.');
    } catch (_) {}

    final nextId = _expenses.fold<int>(0, (max, e) => (e.id ?? 0) > max ? (e.id ?? 0) : max) + 1;
    final created = expense.copyWith(id: nextId);
    _expenses.insert(0, created);
    _recalculateSummary();
    notifyListeners();
    return true;
  }

  Future<bool> updateExpense(ExpenseModel expense) async {
    if (expense.id == null) return false;

    try {
      final response = await DioClient.instance.dio.patch(
        'expenses/${expense.id}/',
        data: expense.toJson(),
      );

      if (response.statusCode == 200 && response.data != null) {
        final updated = ExpenseModel.fromJson(response.data as Map<String, dynamic>);
        final idx = _expenses.indexWhere((e) => e.id == updated.id);
        if (idx != -1) _expenses[idx] = updated;
        _recalculateSummary();
        notifyListeners();
        return true;
      }
    } on DioException catch (e) {
      debugPrint('Update expense API info: $e. Updating locally.');
    } catch (_) {}

    final idx = _expenses.indexWhere((e) => e.id == expense.id);
    if (idx != -1) {
      _expenses[idx] = expense;
      _recalculateSummary();
      notifyListeners();
    }
    return true;
  }

  Future<bool> deleteExpense(int id) async {
    try {
      await DioClient.instance.dio.delete('expenses/$id/');
    } on DioException catch (e) {
      debugPrint('Delete expense API info: $e.');
    } catch (_) {}

    _expenses.removeWhere((e) => e.id == id);
    _recalculateSummary();
    notifyListeners();
    return true;
  }

  void changeMonth(int monthDelta) {
    _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + monthDelta);
    _recalculateSummary();
    fetchData();
  }

  void setMonth(DateTime month) {
    _selectedMonth = DateTime(month.year, month.month);
    _recalculateSummary();
    fetchData();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setPresetFilter(String preset) {
    _selectedPreset = preset;
    notifyListeners();
  }

  void setCategoryFilter(int? categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void setOrdering(String ordering) {
    _ordering = ordering;
    notifyListeners();
  }
}
