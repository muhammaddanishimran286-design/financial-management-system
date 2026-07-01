import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CurrencyConverterScreen extends StatefulWidget {
  const CurrencyConverterScreen({super.key});

  @override
  State<CurrencyConverterScreen> createState() => _CurrencyConverterScreenState();
}

class _CurrencyConverterScreenState extends State<CurrencyConverterScreen> {
  final _amountController = TextEditingController();
  String _fromCurrency = 'MYR';
  String _toCurrency = 'USD';
  double? _convertedAmount;
  double? _exchangeRate;
  bool _isLoading = false;
  String? _errorMessage;
  DateTime? _lastUpdated;

  final List<String> _currencies = [
    'MYR', 'USD', 'EUR', 'GBP', 'JPY',
    'SGD', 'AUD', 'CAD', 'CNY', 'THB',
  ];

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _convert() async {
    if (_amountController.text.isEmpty) return;
    final amount = double.tryParse(_amountController.text);
    if (amount == null) return;

    setState(() { _isLoading = true; _errorMessage = null; });

    try {
      final url = Uri.parse('https://api.exchangerate-api.com/v4/latest/$_fromCurrency');
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final rate = (data['rates'][_toCurrency] as num).toDouble();
        setState(() {
          _exchangeRate = rate;
          _convertedAmount = amount * rate;
          _lastUpdated = DateTime.now();
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Failed to fetch rates. Try again.';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'No internet connection. Please check your network.';
        _isLoading = false;
      });
    }
  }

  void _swapCurrencies() {
    setState(() {
      final temp = _fromCurrency;
      _fromCurrency = _toCurrency;
      _toCurrency = temp;
      _convertedAmount = null;
      _exchangeRate = null;
    });
  }

  Widget _currencyDropdown(String label, String value, ValueChanged<String?> onChanged) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 8, offset: const Offset(0, 3))],
        ),
        child: DropdownButtonFormField<String>(
          value: value,
          decoration: InputDecoration(labelText: label, border: InputBorder.none),
          items: _currencies
              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: const Text('Currency Converter',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [Colors.teal, Colors.tealAccent],
                    begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                children: [
                  Icon(Icons.currency_exchange, color: Colors.white, size: 32),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Live Exchange Rates',
                            style: TextStyle(color: Colors.white,
                                fontWeight: FontWeight.bold, fontSize: 16)),
                        Text('Powered by ExchangeRate-API',
                            style: TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 8, offset: const Offset(0, 3))],
              ),
              child: TextField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Enter Amount',
                  prefixIcon: Icon(Icons.attach_money, color: Colors.teal),
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                _currencyDropdown('From', _fromCurrency,
                        (val) => setState(() => _fromCurrency = val!)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: IconButton(
                    onPressed: _swapCurrencies,
                    icon: const Icon(Icons.swap_horiz, color: Colors.teal, size: 32),
                  ),
                ),
                _currencyDropdown('To', _toCurrency,
                        (val) => setState(() => _toCurrency = val!)),
              ],
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _convert,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Convert',
                    style: TextStyle(color: Colors.white,
                        fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 20),

            if (_errorMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red)),
                child: Row(children: [
                  const Icon(Icons.error, color: Colors.red),
                  const SizedBox(width: 8),
                  Expanded(child: Text(_errorMessage!,
                      style: const TextStyle(color: Colors.red))),
                ]),
              ),

            if (_convertedAmount != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(
                      color: Colors.teal.withOpacity(0.15),
                      blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: Column(
                  children: [
                    const Text('Converted Amount',
                        style: TextStyle(color: Colors.grey)),
                    const SizedBox(height: 8),
                    Text('${_convertedAmount!.toStringAsFixed(2)} $_toCurrency',
                        style: const TextStyle(
                            fontSize: 32, fontWeight: FontWeight.bold,
                            color: Colors.teal)),
                    const SizedBox(height: 8),
                    Text(
                      '1 $_fromCurrency = ${_exchangeRate!.toStringAsFixed(4)} $_toCurrency',
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                    if (_lastUpdated != null)
                      Text(
                        'Updated: ${_lastUpdated!.hour}:${_lastUpdated!.minute.toString().padLeft(2, '0')}',
                        style: const TextStyle(color: Colors.grey, fontSize: 11),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}