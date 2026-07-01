import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/expense.dart';

class DBHelper {
  static final DBHelper instance = DBHelper._internal();

  DBHelper._internal();

  // Save expense
  Future<int> insertExpense(Expense expense) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Get existing expenses
      List<String> expensesJson = prefs.getStringList('expenses') ?? [];

      // Generate new ID
      int newId = DateTime.now().millisecondsSinceEpoch;

      // Create expense with new ID
      Expense newExpense = Expense(
        id: newId,
        title: expense.title,
        amount: expense.amount,
        category: expense.category,
        date: expense.date,
        note: expense.note,
      );

      // Add to list
      expensesJson.add(json.encode(newExpense.toMap()));

      // Save back to prefs
      await prefs.setStringList('expenses', expensesJson);

      print('✅ Expense saved: ${newExpense.title}');
      return newId;
    } catch (e) {
      print('❌ Error saving: $e');
      return -1;
    }
  }

  // Get all expenses
  Future<List<Expense>> getAllExpenses() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      List<String> expensesJson = prefs.getStringList('expenses') ?? [];

      List<Expense> expenses = expensesJson.map((jsonString) {
        Map<String, dynamic> map = json.decode(jsonString);
        return Expense.fromMap(map);
      }).toList();

      // Sort by date (newest first)
      expenses.sort((a, b) => b.date.compareTo(a.date));

      return expenses;
    } catch (e) {
      print('❌ Error loading: $e');
      return [];
    }
  }

  // Get expenses by month
  Future<List<Expense>> getExpensesByMonth(String yearMonth) async {
    final allExpenses = await getAllExpenses();
    return allExpenses
        .where((e) => e.date.startsWith(yearMonth))
        .toList();
  }

  // Get monthly total
  Future<double> getMonthlyTotal(String yearMonth) async {
    final monthExpenses = await getExpensesByMonth(yearMonth);
    double total = 0.0;
    for (var e in monthExpenses) {
      total += e.amount;
    }
    return total;
  }

  // Update expense
  Future<int> updateExpense(Expense expense) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      List<String> expensesJson = prefs.getStringList('expenses') ?? [];

      List<String> updatedList = [];
      for (String jsonString in expensesJson) {
        Map<String, dynamic> map = json.decode(jsonString);
        if (map['id'] == expense.id) {
          // Replace with updated expense
          updatedList.add(json.encode(expense.toMap()));
        } else {
          updatedList.add(jsonString);
        }
      }

      await prefs.setStringList('expenses', updatedList);
      print('✅ Expense updated');
      return 1;
    } catch (e) {
      print('❌ Error updating: $e');
      return 0;
    }
  }

  // Delete expense
  Future<int> deleteExpense(int id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      List<String> expensesJson = prefs.getStringList('expenses') ?? [];

      expensesJson.removeWhere((jsonString) {
        Map<String, dynamic> map = json.decode(jsonString);
        return map['id'] == id;
      });

      await prefs.setStringList('expenses', expensesJson);
      print('✅ Expense deleted');
      return 1;
    } catch (e) {
      print('❌ Error deleting: $e');
      return 0;
    }
  }

  // Clear all expenses (for testing)
  Future<void> clearAllExpenses() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('expenses');
    print('🧹 All expenses cleared');
  }
}