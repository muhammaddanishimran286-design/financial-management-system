import 'package:flutter/material.dart';
import '../database/simple_storage.dart';
import '../models/expense.dart';

class TestScreen extends StatefulWidget {
  const TestScreen({super.key});

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  List<Expense> _expenses = [];

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  Future<void> _loadExpenses() async {
    final expenses = await SimpleStorage.instance.getExpenses();
    setState(() {
      _expenses = expenses;
    });
  }

  Future<void> _saveTestExpense() async {
    if (_titleController.text.isEmpty || _amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    final expense = Expense(
      title: _titleController.text,
      amount: double.parse(_amountController.text),
      category: 'Test',
      date: DateTime.now().toIso8601String().split('T')[0],
      note: '',
    );

    await SimpleStorage.instance.saveExpense(expense);
    _titleController.clear();
    _amountController.clear();
    await _loadExpenses();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saved!'), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Storage'),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Amount',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveTestExpense,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Save Test Expense'),
            ),
            const SizedBox(height: 20),
            const Text('Saved Expenses:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Expanded(
              child: ListView.builder(
                itemCount: _expenses.length,
                itemBuilder: (context, index) {
                  final expense = _expenses[index];
                  return Card(
                    child: ListTile(
                      title: Text(expense.title),
                      subtitle: Text('RM${expense.amount}'),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}