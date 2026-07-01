import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../database/db_helper.dart';
import '../models/expense.dart';

class MonthlyReportScreen extends StatefulWidget {
  const MonthlyReportScreen({super.key});

  @override
  State<MonthlyReportScreen> createState() => _MonthlyReportScreenState();
}

class _MonthlyReportScreenState extends State<MonthlyReportScreen> {
  DateTime _selectedMonth = DateTime.now();
  List<Expense> _expenses = [];
  double _total = 0.0;
  Map<String, double> _categoryTotals = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final monthKey = DateFormat('yyyy-MM').format(_selectedMonth);
    final expenses = await DBHelper.instance.getExpensesByMonth(monthKey);
    final total = await DBHelper.instance.getMonthlyTotal(monthKey);
    final Map<String, double> categoryTotals = {};

    for (var e in expenses) {
      categoryTotals[e.category] = (categoryTotals[e.category] ?? 0) + e.amount;
    }

    setState(() {
      _expenses = expenses;
      _total = total;
      _categoryTotals = categoryTotals;
    });
  }

  void _changeMonth(int delta) {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + delta);
    });
    _loadData();
  }

  Color _categoryColor(String category) {
    const colors = {
      'Food': Colors.orange,
      'Transport': Colors.blue,
      'Shopping': Colors.pink,
      'Bills': Colors.purple,
      'Health': Colors.green,
      'Entertainment': Colors.red,
      'Others': Colors.teal,
    };
    return colors[category] ?? Colors.grey;
  }

  List<PieChartSectionData> _getPieSections() {
    if (_categoryTotals.isEmpty) return [];
    return _categoryTotals.entries.map((entry) {
      final percentage = (entry.value / _total) * 100;
      return PieChartSectionData(
        color: _categoryColor(entry.key),
        value: entry.value,
        title: '${percentage.toStringAsFixed(0)}%',
        radius: 80,
        titleStyle: const TextStyle(
            fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: const Text('Monthly Report',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(14)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left, color: Colors.teal),
                    onPressed: () => _changeMonth(-1),
                  ),
                  Text(DateFormat('MMMM yyyy').format(_selectedMonth),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.chevron_right, color: Colors.teal),
                    onPressed: () => _changeMonth(1),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [Colors.teal, Colors.tealAccent],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Text('Total Spent', style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 8),
                  Text('RM ${_total.toStringAsFixed(2)}',
                      style: const TextStyle(
                          color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                  Text('${_expenses.length} transactions',
                      style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            if (_categoryTotals.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: Colors.white, borderRadius: BorderRadius.circular(16)),
                child: Column(
                  children: [
                    const Text('Spending by Category',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 200,
                      child: PieChart(PieChartData(
                        sections: _getPieSections(),
                        centerSpaceRadius: 40,
                        sectionsSpace: 2,
                      )),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: _categoryTotals.entries.map((entry) {
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 12, height: 12,
                              decoration: BoxDecoration(
                                  color: _categoryColor(entry.key),
                                  shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${entry.key}: RM ${entry.value.toStringAsFixed(2)}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            if (_expenses.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(30),
                  child: Column(
                    children: [
                      Icon(Icons.bar_chart, size: 60, color: Colors.grey[400]),
                      const SizedBox(height: 12),
                      Text('No expenses for this month.',
                          style: TextStyle(color: Colors.grey[500])),
                    ],
                  ),
                ),
              )
            else
              Container(
                decoration: BoxDecoration(
                    color: Colors.white, borderRadius: BorderRadius.circular(16)),
                child: Column(
                  children: _categoryTotals.entries.map((entry) {
                    final percentage = _total > 0 ? (entry.value / _total * 100) : 0.0;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(children: [
                                CircleAvatar(
                                    radius: 8,
                                    backgroundColor: _categoryColor(entry.key)),
                                const SizedBox(width: 8),
                                Text(entry.key,
                                    style: const TextStyle(fontWeight: FontWeight.w500)),
                              ]),
                              Text(
                                'RM ${entry.value.toStringAsFixed(2)} (${percentage.toStringAsFixed(0)}%)',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          LinearProgressIndicator(
                            value: percentage / 100,
                            backgroundColor: Colors.grey[200],
                            valueColor: AlwaysStoppedAnimation<Color>(
                                _categoryColor(entry.key)),
                            minHeight: 6,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          const Divider(),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}