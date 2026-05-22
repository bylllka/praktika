import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

void main() => runApp(const FinanceApp());

class FinanceApp extends StatelessWidget {
  const FinanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.indigo, useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> _transactions = [];
  double _totalBalance = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // Локальное сохранение данных
  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString('transactions');
    if (data != null) {
      setState(() {
        _transactions = List<Map<String, dynamic>>.from(json.decode(data));
        _totalBalance = _transactions.fold(0, (sum, item) => sum + item['amount']);
      });
    }
  }

  Future<void> _addTransaction(String title, double amount) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _transactions.insert(0, {
        'title': title,
        'amount': amount,
        'date': DateFormat('dd.MM.yyyy').format(DateTime.now()),
      });
      _totalBalance += amount;
    });
    await prefs.setString('transactions', json.encode(_transactions));
  }

  @override
  Widget build(BuildContext context) {
    // Адаптивность: определяем ширину экрана
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isTablet = screenWidth > 600;

    return Scaffold(
      appBar: AppBar(title: const Text('Мои Финансы'), centerTitle: true),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 800), // Ограничение для планшетов
          padding: EdgeInsets.all(isTablet ? 40 : 16),
          child: Column(
            children: [
              _buildBalanceCard(isTablet),
              const SizedBox(height: 20),
              Expanded(child: _buildTransactionList()),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBalanceCard(bool isTablet) {
    return Card(
      color: Colors.indigo,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text('Текущий баланс', style: TextStyle(color: Colors.white70, fontSize: 16)),
            Text(
              '${_totalBalance.toStringAsFixed(2)} ₽',
              style: TextStyle(
                color: Colors.white,
                fontSize: isTablet ? 48 : 32,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionList() {
    return ListView.builder(
      itemCount: _transactions.length,
      itemBuilder: (context, index) {
        final item = _transactions[index];
        return ListTile(
          leading: const CircleAvatar(child: Icon(Icons.shopping_cart)),
          title: Text(item['title']),
          subtitle: Text(item['date']),
          trailing: Text(
            '${item['amount']} ₽',
            style: TextStyle(
              color: item['amount'] < 0 ? Colors.red : Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      },
    );
  }

  void _showAddDialog() {
    final titleController = TextEditingController();
    final amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Новая операция'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Название')),
            TextField(
              controller: amountController,
              decoration: const InputDecoration(labelText: 'Сумма'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.isNotEmpty && amountController.text.isNotEmpty) {
                _addTransaction(titleController.text, double.parse(amountController.text));
                Navigator.pop(context);
              }
            },
            child: const Text('Добавить'),
          ),
        ],
      ),
    );
  }
}