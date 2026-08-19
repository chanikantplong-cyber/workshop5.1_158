import 'package:flutter/material.dart';
import '../../models/note.dart';
import '../../repository/note_repository.dart';

class AddExpenseScreen extends StatefulWidget {
  final Expense? expense;
  const AddExpenseScreen({super.key, this.expense});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _title = TextEditingController();
  final _amount = TextEditingController();
  String _type = 'expense';
  String _category = kCategories.first;

  @override
  void initState() {
    if (widget.expense != null) {
      _title.text = widget.expense!.title;
      _amount.text = widget.expense!.amount.toString();
      _type = widget.expense!.type;
      _category = widget.expense!.category;
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final isIncome = _type == 'income';
    final color = isIncome ? Colors.green : Colors.red;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Expense"),
        actions: [
          widget.expense != null
              ? IconButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        content:
                            const Text("คุณต้องการจะลบข้อมูลใช่หรือไม่"),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: const Text("No"),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              _deleteExpense();
                            },
                            child: const Text("Yes"),
                          ),
                        ],
                      ),
                    );
                  },
                  icon: const Icon(Icons.delete_outline),
                )
              : const SizedBox(),
          IconButton(
            onPressed: widget.expense == null ? _insertExpense : _updateExpense,
            icon: const Icon(Icons.done_outline_rounded),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Text('รายจ่าย'),
                    selected: _type == 'expense',
                    onSelected: (_) => setState(() => _type = 'expense'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ChoiceChip(
                    label: const Text('รายรับ'),
                    selected: _type == 'income',
                    onSelected: (_) => setState(() => _type = 'income'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: color,
              ),
              decoration: const InputDecoration(
                hintText: "0.00",
                border: InputBorder.none,
              ),
            ),
            const Divider(),
            const SizedBox(height: 10),
            TextField(
              controller: _title,
              decoration: InputDecoration(
                hintText: "Title",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 15),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kCategories.map((cat) {
                return ChoiceChip(
                  label: Text(cat),
                  selected: _category == cat,
                  onSelected: (_) => setState(() => _category = cat),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  _insertExpense() async {
    final expense = Expense(
      title: _title.text,
      category: _category,
      type: _type,
      amount: double.tryParse(_amount.text) ?? 0,
      createdAt: DateTime.now(),
    );
    await ExpenseRepository.insert(expense: expense);
    if (mounted) Navigator.pop(context);
  }

  _updateExpense() async {
    final expense = Expense(
      id: widget.expense!.id!,
      title: _title.text,
      category: _category,
      type: _type,
      amount: double.tryParse(_amount.text) ?? 0,
      createdAt: widget.expense!.createdAt,
    );
    await ExpenseRepository.update(expense: expense);
    if (mounted) Navigator.pop(context);
  }

  _deleteExpense() async {
    ExpenseRepository.delete(expense: widget.expense!).then((e) {
      Navigator.pop(context);
    });
  }
}