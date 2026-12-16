import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/expense_model.dart';
import '../models/summary_model.dart';
import '../repositories/expense_repository.dart';

class ExpenseProvider extends ChangeNotifier {
  ExpenseProvider({ExpenseRepository? repository})
      : _repository = repository ?? ExpenseRepository() {
    _loadBudget();
  }

  final ExpenseRepository _repository;
  List<ExpenseModel> _expenses = [];
  ExpenseSummaryModel? _summary;
  bool _isLoading = false;
  bool _isOffline = false;
  String? _errorMessage;
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  String _searchQuery = '';
  String _selectedPreset = 'All Month';
  int? _selectedCategoryId;
  String _ordering = '-date';
  double _monthlyBudget = 25000.0;

  List<ExpenseModel> get expenses => _expenses;
  ExpenseSummaryModel? get summary => _summary;
  bool get isLoading => _isLoading;
  bool get isOffline => _isOffline;
  String? get errorMessage => _errorMessage;
  DateTime get selectedMonth => _selectedMonth;
  String get searchQuery => _searchQuery;
  String get selectedPreset => _selectedPreset;
  int? get selectedCategoryId => _selectedCategoryId;
  String get ordering => _ordering;
  double get monthlyBudget => _monthlyBudget;
  static const _budgetPrefKey = 'user_monthly_budget';

  List<ExpenseModel> get filteredExpenses {
    var result = [..._expenses];
    if (_selectedPreset == 'Last 7 Days') {
      final cutoff = DateTime.now().subtract(const Duration(days: 7));
      result = result.where((expense) => expense.date.isAfter(cutoff)).toList();
    }
    return result;
  }

  double get filteredTotalSum =>
      filteredExpenses.fold(0, (total, expense) => total + expense.amount);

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

  Future<void> fetchData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    final month =
        '${_selectedMonth.year}-${_selectedMonth.month.toString().padLeft(2, '0')}';
    try {
      final result = await _repository.load(month: month, filters: {
        'ordering': _ordering,
        if (_selectedCategoryId != null) 'category': _selectedCategoryId,
        if (_searchQuery.isNotEmpty) 'search': _searchQuery
      });
      _expenses = result.expenses;
      _summary = result.summary;
      _isOffline = result.isOffline;
      if (_isOffline && _expenses.isEmpty) {
        _errorMessage = 'No connection and no saved data yet.';
      }
    } catch (_) {
      _errorMessage =
          'Could not load your transactions. Check that the Paisio service is running.';
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addExpense(ExpenseModel expense) =>
      _save(() => _repository.create(expense), 'Could not add this expense.');
  Future<bool> updateExpense(ExpenseModel expense) => expense.id == null
      ? Future.value(false)
      : _save(
          () => _repository.update(expense), 'Could not update this expense.');

  Future<bool> _save(
      Future<ExpenseModel> Function() action, String message) async {
    try {
      await action();
      await fetchData();
      return true;
    } catch (_) {
      _errorMessage = message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteExpense(int id) async {
    try {
      await _repository.delete(id);
      await fetchData();
      return true;
    } catch (_) {
      _errorMessage = 'Could not delete this expense.';
      notifyListeners();
      return false;
    }
  }

  void changeMonth(int monthDelta) {
    _selectedMonth =
        DateTime(_selectedMonth.year, _selectedMonth.month + monthDelta);
    fetchData();
  }

  void setMonth(DateTime month) {
    _selectedMonth = DateTime(month.year, month.month);
    fetchData();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    fetchData();
  }

  void setPresetFilter(String preset) {
    _selectedPreset = preset;
    notifyListeners();
  }

  void setCategoryFilter(int? categoryId) {
    _selectedCategoryId = categoryId;
    fetchData();
  }

  void setOrdering(String ordering) {
    _ordering = ordering;
    fetchData();
  }
}
