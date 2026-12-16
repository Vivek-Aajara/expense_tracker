import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../models/expense_model.dart';
import '../../models/summary_model.dart';

/// SQLite cache for the last successfully synced account data.
class ExpenseCache {
  ExpenseCache._();
  static final instance = ExpenseCache._();

  Database? _database;

  Future<Database> get _db async => _database ??= await openDatabase(
        join(await getDatabasesPath(), 'paisio_cache.db'),
        version: 1,
        onCreate: (db, _) async {
          await db.execute(
              'CREATE TABLE expenses(id INTEGER PRIMARY KEY, payload TEXT NOT NULL)');
          await db.execute(
              'CREATE TABLE summaries(month TEXT PRIMARY KEY, payload TEXT NOT NULL)');
        },
      );

  Future<void> saveExpenses(List<ExpenseModel> expenses) async {
    if (kIsWeb) return;
    final db = await _db;
    final batch = db.batch()..delete('expenses');
    for (final expense in expenses) {
      if (expense.id != null) {
        batch.insert('expenses',
            {'id': expense.id, 'payload': jsonEncode(expense.toJson())});
      }
    }
    await batch.commit(noResult: true);
  }

  Future<List<ExpenseModel>> loadExpenses() async {
    if (kIsWeb) return const [];
    final db = await _db;
    final rows = await db.query('expenses', orderBy: 'id DESC');
    return rows
        .map((row) => ExpenseModel.fromJson(
            jsonDecode(row['payload'] as String) as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveSummary(ExpenseSummaryModel summary) async {
    if (kIsWeb) return;
    final db = await _db;
    await db.insert('summaries',
        {'month': summary.month, 'payload': jsonEncode(summary.toJson())},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<ExpenseSummaryModel?> loadSummary(String month) async {
    if (kIsWeb) return null;
    final db = await _db;
    final rows = await db.query('summaries',
        where: 'month = ?', whereArgs: [month], limit: 1);
    return rows.isEmpty
        ? null
        : ExpenseSummaryModel.fromJson(
            jsonDecode(rows.first['payload'] as String)
                as Map<String, dynamic>);
  }
}
