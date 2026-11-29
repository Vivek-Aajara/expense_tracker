import 'package:dio/dio.dart';

import '../core/cache/expense_cache.dart';
import '../core/network/dio_client.dart';
import '../models/expense_model.dart';
import '../models/summary_model.dart';

class ExpenseLoadResult {
  const ExpenseLoadResult(
      {required this.expenses, required this.summary, required this.isOffline});
  final List<ExpenseModel> expenses;
  final ExpenseSummaryModel? summary;
  final bool isOffline;
}

class ExpenseRepository {
  ExpenseRepository({Dio? client, ExpenseCache? cache})
      : _client = client ?? DioClient.instance.dio,
        _cache = cache ?? ExpenseCache.instance;
  final Dio _client;
  final ExpenseCache _cache;

  Future<ExpenseLoadResult> load(
      {required String month, Map<String, dynamic>? filters}) async {
    try {
      final responses = await Future.wait([
        _client.get('transactions/summary/', queryParameters: {'month': month}),
        _client.get('transactions/', queryParameters: {
          ...?filters,
          // Keep the list in step with the month used for the dashboard
          // summary. The API accepts this explicit month filter.
          'month': month,
        })
      ]);
      final summary = ExpenseSummaryModel.fromJson(
          responses[0].data as Map<String, dynamic>);
      final page = responses[1].data;
      final items = page is List ? page : (page['results'] as List? ?? []);
      final expenses = items
          .map((item) => ExpenseModel.fromJson(item as Map<String, dynamic>))
          .toList();
      await _cache.saveExpenses(expenses);
      await _cache.saveSummary(summary);
      return ExpenseLoadResult(
          expenses: expenses, summary: summary, isOffline: false);
    } on DioException {
      return ExpenseLoadResult(
          expenses: await _cache.loadExpenses(),
          summary: await _cache.loadSummary(month),
          isOffline: true);
    }
  }

  Future<ExpenseModel> create(ExpenseModel expense) async =>
      ExpenseModel.fromJson(
          (await _client.post('transactions/', data: expense.toJson())).data
              as Map<String, dynamic>);
  Future<ExpenseModel> update(ExpenseModel expense) async =>
      ExpenseModel.fromJson((await _client.patch('transactions/${expense.id}/',
              data: expense.toJson()))
          .data as Map<String, dynamic>);
  Future<void> delete(int id) => _client.delete('transactions/$id/');
}
