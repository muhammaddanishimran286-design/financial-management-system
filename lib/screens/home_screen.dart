import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/db_helper.dart';
import '../models/expense.dart';
import 'add_expense_screen.dart';
import 'expense_list_screen.dart';
import 'monthly_report_screen.dart';
import 'currency_converter_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double _monthlyTotal = 0.0;
  double _monthlyLimit = 1000.0;
  List<Expense> _recentExpenses = [];
  final String _currentMonth = DateFormat('yyyy-MM').format(DateTime.now());
  final String _displayMonth = DateFormat('MMMM yyyy').format(DateTime.now());
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    print('=== LOADING HOME DATA ===');
    try {
      final prefs = await SharedPreferences.getInstance();
      final total = await DBHelper.instance.getMonthlyTotal(_currentMonth);
      final expenses = await DBHelper.instance.getExpensesByMonth(_currentMonth);

      print('Monthly total: $total');
      print('Number of expenses: ${expenses.length}');

      setState(() {
        _monthlyLimit = prefs.getDouble('monthly_limit') ?? 1000.0;
        _monthlyTotal = total;
        _recentExpenses = expenses.take(5).toList();
      });
    } catch (e) {
      print('Error loading data: $e');
    }
    print('=== LOADING COMPLETE ===');
  }

  double get _progress =>
      _monthlyLimit > 0 ? (_monthlyTotal / _monthlyLimit).clamp(0.0, 1.0) : 0.0;

  Color get _progressColor {
    if (_progress < 0.5) return Colors.green;
    if (_progress < 0.8) return Colors.orange;
    return Colors.red;
  }

  void _onNavTap(int index) {
    if (index == 0) return;

    setState(() => _selectedIndex = index);

    Widget screen;
    switch (index) {
      case 1:
        screen = const ExpenseListScreen();
        break;
      case 2:
        screen = const MonthlyReportScreen();
        break;
      case 3:
        screen = const CurrencyConverterScreen();
        break;
      case 4:
        screen = const SettingsScreen();
        break;
      default:
        return;
    }

    Navigator.push(context, MaterialPageRoute(builder: (_) => screen))
        .then((_) {
      setState(() => _selectedIndex = 0);
      _loadData(); // Refresh data when returning from other screens
    });
  }

  IconData _categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food': return Icons.restaurant;
      case 'transport': return Icons.directions_car;
      case 'shopping': return Icons.shopping_bag;
      case 'bills': return Icons.receipt;
      case 'health': return Icons.medical_services;
      case 'entertainment': return Icons.movie;
      default: return Icons.attach_money;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: const Text('Expenses Tracker',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadData,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Month Display
              Text(_displayMonth,
                  style: const TextStyle(fontSize: 16, color: Colors.grey)),
              const SizedBox(height: 12),

              // Summary Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Colors.teal, Colors.tealAccent],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.teal.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 5))
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Total Spent This Month',
                        style: TextStyle(color: Colors.white70, fontSize: 14)),
                    const SizedBox(height: 8),
                    Text('RM ${_monthlyTotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: _progress,
                        backgroundColor: Colors.white30,
                        valueColor: AlwaysStoppedAnimation<Color>(_progressColor),
                        minHeight: 10,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${(_progress * 100).toStringAsFixed(0)}% of limit used',
                            style: const TextStyle(color: Colors.white70, fontSize: 12)),
                        Text('Limit: RM ${_monthlyLimit.toStringAsFixed(2)}',
                            style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Warning if over limit
              if (_progress >= 1.0)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.warning, color: Colors.red),
                      SizedBox(width: 8),
                      Text('You have exceeded your monthly limit!',
                          style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),

              const SizedBox(height: 16),

              // Stats Cards
              Row(
                children: [
                  _statCard('Remaining',
                      'RM ${(_monthlyLimit - _monthlyTotal).toStringAsFixed(2)}',
                      Icons.account_balance_wallet, Colors.blue),
                  const SizedBox(width: 12),
                  _statCard('Transactions', '${_recentExpenses.length}',
                      Icons.receipt_long, Colors.purple),
                ],
              ),
              const SizedBox(height: 20),

              // Recent Expenses Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Recent Expenses',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  TextButton(
                    onPressed: () => _onNavTap(1),
                    child: const Text('See All', style: TextStyle(color: Colors.teal)),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Recent Expenses List
              _recentExpenses.isEmpty
                  ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(30),
                  child: Column(
                    children: [
                      Icon(Icons.inbox, size: 60, color: Colors.grey[400]),
                      const SizedBox(height: 12),
                      Text('No expenses this month.\nTap + to add one!',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey[500])),
                    ],
                  ),
                ),
              )
                  : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _recentExpenses.length,
                itemBuilder: (context, index) {
                  final expense = _recentExpenses[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.teal[50],
                        child: Icon(_categoryIcon(expense.category),
                            color: Colors.teal),
                      ),
                      title: Text(expense.title,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(expense.category),
                      trailing: Text(
                        'RM ${expense.amount.toStringAsFixed(2)}',
                        style: const TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                            fontSize: 15),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),

      // Floating Action Button
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
          );
          print('Returned from Add Expense with result: $result');
          _loadData(); // Always refresh when returning
        },
        backgroundColor: Colors.teal,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Expense', style: TextStyle(color: Colors.white)),
      ),

      // Bottom Navigation Bar
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onNavTap,
        selectedItemColor: Colors.teal,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Expenses'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Report'),
          BottomNavigationBarItem(icon: Icon(Icons.currency_exchange), label: 'Currency'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }

  // Stat Card Widget
  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 3))
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.1),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  Text(value,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 13),
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}