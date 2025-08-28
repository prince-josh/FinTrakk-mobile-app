import 'package:expense_savings_tracker/providers/auth_provider.dart';
import 'package:expense_savings_tracker/util/cards.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:expense_savings_tracker/providers/expenses_provider.dart';
import 'package:expense_savings_tracker/providers/categories_provider.dart';
import 'package:expense_savings_tracker/models/category.dart' as model;
import 'package:flutter_slidable/flutter_slidable.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _initialized = false;

  void _showAddExpenseDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color.fromRGBO(19, 19, 19, 1),
          title: const Text(
            'Add Expense',
            style: TextStyle(color: Colors.white),
          ),
          content: const SizedBox(
            height: 350,
            child: SingleChildScrollView(
              child: _AddExpenseForm(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  void _showEditExpenseDialog(BuildContext context, int expenseIndex) {
    final expense = context.read<ExpensesProvider>().expenses[expenseIndex];
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color.fromRGBO(19, 19, 19, 1),
          title: const Text(
            'Edit Expense',
            style: TextStyle(color: Colors.white),
          ),
          content: _EditExpenseForm(expenseId: expense.id, initial: expense),
        );
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        try {
          await Future.wait(<Future<void>>[
            context.read<CategoriesProvider>().fetchCategories(),
            context.read<ExpensesProvider>().fetchExpenses(),
          ]);
        } catch (_) {}
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // double width = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: const Color.fromRGBO(19, 19, 19, 1),
      appBar: AppBar(
        title: const Text(
          'Expense Tracker',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color.fromRGBO(109, 103, 201, 1),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            color: Colors.white,
            onPressed: () {
              context.read<AuthProvider>().logout();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: SingleChildScrollView(
            child: Column(
              children: [
                //cards
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ExpenseCard(
                        icon: Icons.wallet,
                        amount: context.watch<ExpensesProvider>().totalExpense,
                        title: 'Total Expense',
                        iconColor: const Color.fromRGBO(102, 116, 234, 1),
                        formattedAmount: context
                            .watch<ExpensesProvider>()
                            .totalExpenseFormatted,
                      ),
                      ExpenseCard(
                        icon: Icons.calendar_month,
                        amount:
                            context.watch<ExpensesProvider>().thisMonthExpense,
                        title: 'This Month',
                        iconColor: const Color.fromRGBO(245, 87, 108, 1),
                        formattedAmount: context
                            .watch<ExpensesProvider>()
                            .thisMonthExpenseFormatted,
                      ),
                      ExpenseCard(
                        icon: Icons.trending_up,
                        amount: context.watch<ExpensesProvider>().dailyAverage,
                        title: 'Daily Average',
                        iconColor: const Color.fromRGBO(67, 233, 123, 1),
                        formattedAmount: context
                            .watch<ExpensesProvider>()
                            .dailyAverageFormatted,
                      ),
                    ],
                  ),
                ),
                //tabs

                //filter

                const SizedBox(height: 16),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Expenses',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Builder(
                  builder: (BuildContext context) {
                    final expenses = context.watch<ExpensesProvider>().expenses;
                    final provider = context.watch<ExpensesProvider>();
                    if (expenses.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24.0),
                        child: Text(
                          'No expenses yet',
                          style: TextStyle(color: Colors.white54),
                        ),
                      );
                    }
                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: expenses.length,
                      separatorBuilder: (_, __) =>
                          const Divider(color: Colors.white12),
                      itemBuilder: (BuildContext context, int index) {
                        final e = expenses[index];
                        final date =
                            '${e.date.year}-${e.date.month.toString().padLeft(2, '0')}-${e.date.day.toString().padLeft(2, '0')}';
                        return Slidable(
                          key: ValueKey('expense_${e.hashCode}_$index'),
                          endActionPane: ActionPane(
                            motion: const DrawerMotion(),
                            children: [
                              SlidableAction(
                                onPressed: (_) {
                                  _showEditExpenseDialog(context, index);
                                },
                                backgroundColor: const Color(0xFF21B7CA),
                                foregroundColor: Colors.white,
                                icon: Icons.edit,
                                label: 'Edit',
                              ),
                              SlidableAction(
                                onPressed: (_) async {
                                  await context
                                      .read<ExpensesProvider>()
                                      .deleteExpense(e.id);
                                },
                                backgroundColor: const Color(0xFFB00020),
                                foregroundColor: Colors.white,
                                icon: Icons.delete,
                                label: 'Delete',
                              ),
                            ],
                          ),
                          child: ListTile(
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 8.0),
                            leading: const Icon(Icons.receipt_long,
                                color: Colors.white70),
                            title: Text(
                              e.description.isEmpty ? 'Expense' : e.description,
                              style: const TextStyle(color: Colors.white),
                            ),
                            subtitle: Text(
                              '${e.category} • ${e.paymentMethod} • $date',
                              style: const TextStyle(color: Colors.white60),
                            ),
                            trailing: Text(
                              provider.formatCurrency(e.amount),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color.fromRGBO(109, 103, 201, 1),
        onPressed: () {
          _showAddExpenseDialog(context);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _AddExpenseForm extends StatefulWidget {
  const _AddExpenseForm();

  @override
  State<_AddExpenseForm> createState() => _AddExpenseFormState();
}

class _AddExpenseFormState extends State<_AddExpenseForm> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  String? _category; // stores category id as string
  String? _paymentMethod;
  DateTime? _date;

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final List<model.Category> categories =
        context.watch<CategoriesProvider>().categories;
    return Column(
      children: [
        TextField(
          controller: _amountController,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Enter expense amount (₦)',
            label: Text('Amount (₦)'),
            hintStyle: TextStyle(color: Colors.white54),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(8.0)),
              borderSide: BorderSide(color: Colors.white54),
            ),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _descriptionController,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Enter expense description',
            label: Text('Description'),
            hintStyle: TextStyle(color: Colors.white54),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(8.0)),
              borderSide: BorderSide(color: Colors.white54),
            ),
          ),
        ),
        const SizedBox(height: 10),
        DropdownMenu<String>(
          textStyle: const TextStyle(color: Colors.white),
          label: const Text('Select Category'),
          width: width,
          initialSelection: _category,
          dropdownMenuEntries: categories
              .map((model.Category c) => DropdownMenuEntry<String>(
                  value: c.id.toString(), label: c.name))
              .toList(),
          onSelected: (String? value) {
            setState(() {
              _category = value;
            });
          },
        ),
        const SizedBox(height: 10),
        DropdownMenu<String>(
          textStyle: const TextStyle(color: Colors.white),
          label: const Text('Select Payment Method'),
          width: width,
          initialSelection: _paymentMethod,
          dropdownMenuEntries: const <DropdownMenuEntry<String>>[
            DropdownMenuEntry(value: 'cash', label: 'cash'),
            DropdownMenuEntry(value: 'bank', label: 'bank'),
            DropdownMenuEntry(value: 'card', label: 'card'),
            DropdownMenuEntry(value: 'other', label: 'other'),
          ],
          onSelected: (String? value) {
            setState(() {
              _paymentMethod = value;
            });
          },
        ),
        const SizedBox(height: 10),
        TextField(
          readOnly: true,
          controller: TextEditingController(
            text: _date == null
                ? ''
                : '${_date!.year}-${_date!.month.toString().padLeft(2, '0')}-${_date!.day.toString().padLeft(2, '0')}',
          ),
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Select Date',
            label: Text('Date'),
            hintStyle: TextStyle(color: Colors.white54),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(8.0)),
              borderSide: BorderSide(color: Colors.white54),
            ),
          ),
          onTap: () async {
            FocusScope.of(context).requestFocus(FocusNode());
            final DateTime? pickedDate = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            if (pickedDate != null) {
              setState(() {
                _date = pickedDate;
              });
            }
          },
        ),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerRight,
          child: ElevatedButton(
            onPressed: () {
              final double? amount = double.tryParse(_amountController.text);
              if (amount == null ||
                  _category == null ||
                  _paymentMethod == null ||
                  _date == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content:
                          Text('Please complete all fields with valid data.')),
                );
                return;
              }
              final int categoryId = int.parse(_category!);
              context.read<ExpensesProvider>().createExpense(
                    amount: amount,
                    categoryId: categoryId,
                    description: _descriptionController.text.trim(),
                    paymentMethod: _paymentMethod!,
                    date: _date!,
                  );
              Navigator.of(context).pop();
            },
            child: const Text('Add'),
          ),
        )
      ],
    );
  }
}

class _EditExpenseForm extends StatefulWidget {
  const _EditExpenseForm({required this.expenseId, required this.initial});

  final int expenseId;
  final dynamic initial; // using dynamic to avoid import cycles

  @override
  State<_EditExpenseForm> createState() => _EditExpenseFormState();
}

class _EditExpenseFormState extends State<_EditExpenseForm> {
  late final TextEditingController _amountController;
  late final TextEditingController _descriptionController;
  String? _categoryId;
  String? _paymentMethod;
  DateTime? _date;

  @override
  void initState() {
    super.initState();
    _amountController =
        TextEditingController(text: widget.initial.amount.toString());
    _descriptionController =
        TextEditingController(text: widget.initial.description);
    _categoryId = null; // will be set by dropdown when user chooses
    _paymentMethod = widget.initial.paymentMethod;
    _date = widget.initial.date;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final List<model.Category> categories =
        context.watch<CategoriesProvider>().categories;
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              label: Text('Amount (₦)'),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(8.0)),
                borderSide: BorderSide(color: Colors.white54),
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _descriptionController,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              label: Text('Description'),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(8.0)),
                borderSide: BorderSide(color: Colors.white54),
              ),
            ),
          ),
          const SizedBox(height: 10),
          DropdownMenu<String>(
            textStyle: const TextStyle(color: Colors.white),
            label: const Text('Select Category'),
            width: width,
            initialSelection: _categoryId,
            dropdownMenuEntries: categories
                .map((model.Category c) => DropdownMenuEntry<String>(
                    value: c.id.toString(), label: c.name))
                .toList(),
            onSelected: (String? value) {
              setState(() {
                _categoryId = value;
              });
            },
          ),
          const SizedBox(height: 10),
          DropdownMenu<String>(
            textStyle: const TextStyle(color: Colors.white),
            label: const Text('Select Payment Method'),
            width: width,
            initialSelection: _paymentMethod,
            dropdownMenuEntries: const <DropdownMenuEntry<String>>[
              DropdownMenuEntry(value: 'cash', label: 'cash'),
              DropdownMenuEntry(value: 'bank', label: 'bank'),
              DropdownMenuEntry(value: 'card', label: 'card'),
              DropdownMenuEntry(value: 'other', label: 'other'),
            ],
            onSelected: (String? value) {
              setState(() {
                _paymentMethod = value;
              });
            },
          ),
          const SizedBox(height: 10),
          TextField(
            readOnly: true,
            controller: TextEditingController(
              text: _date == null
                  ? ''
                  : '${_date!.year}-${_date!.month.toString().padLeft(2, '0')}-${_date!.day.toString().padLeft(2, '0')}',
            ),
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              label: Text('Date'),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(8.0)),
                borderSide: BorderSide(color: Colors.white54),
              ),
            ),
            onTap: () async {
              FocusScope.of(context).requestFocus(FocusNode());
              final DateTime? pickedDate = await showDatePicker(
                context: context,
                initialDate: _date ?? DateTime.now(),
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );
              if (pickedDate != null) {
                setState(() {
                  _date = pickedDate;
                });
              }
            },
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () async {
                  final double? amount =
                      double.tryParse(_amountController.text);
                  if (amount == null ||
                      _paymentMethod == null ||
                      _date == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content:
                            Text('Please complete all fields with valid data.'),
                      ),
                    );
                    return;
                  }
                  final int categoryId = int.tryParse(_categoryId ?? '') ?? 0;
                  await context.read<ExpensesProvider>().updateExpense(
                        id: widget.expenseId,
                        amount: amount,
                        categoryId: categoryId,
                        description: _descriptionController.text.trim(),
                        paymentMethod: _paymentMethod!,
                        date: _date!,
                      );
                  if (!mounted) return;
                  // ignore: use_build_context_synchronously
                  Navigator.of(context).pop();
                },
                child: const Text('Save'),
              ),
            ],
          )
        ],
      ),
    );
  }
}
