import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../core/app_theme.dart';
import '../../core/session_controller.dart';
import '../../core/widgets.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key, required this.session});

  final SessionController session;

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  List<Map<String, dynamic>> _expenses = [];
  List<Map<String, dynamic>> _categories = [];
  String _total = '0.00';
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        widget.session.api.get('/expenses'),
        widget.session.api.get('/services'),
      ]);
      if (!mounted) return;
      final expenses = Map<String, dynamic>.from(results[0] as Map);
      setState(() {
        _expenses = _asMapList(expenses['items']);
        _total = expenses['total_amount']?.toString() ?? '0.00';
        _categories = _asMapList(results[1]);
      });
    } catch (error) {
      if (mounted) setState(() => _error = readableError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _editExpense({Map<String, dynamic>? expense}) async {
    final value = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) =>
          _ExpenseEditor(expense: expense, categories: _categories),
    );
    if (value == null) return;
    try {
      final id = expense?['id'];
      if (id == null) {
        await widget.session.api.post('/expenses', body: value);
      } else {
        await widget.session.api.put('/expenses/$id', body: value);
      }
      if (!mounted) return;
      showAppMessage(
        context,
        id == null ? 'Expense added.' : 'Expense updated.',
      );
      await _load();
    } catch (error) {
      if (mounted) showAppMessage(context, readableError(error), error: true);
    }
  }

  Future<void> _deleteExpense(Map<String, dynamic> expense) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete expense?'),
        content: Text(
          'Remove "${expense['title']}" from your expense history?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await widget.session.api.delete('/expenses/${expense['id']}');
      if (!mounted) return;
      showAppMessage(context, 'Expense deleted.');
      await _load();
    } catch (error) {
      if (mounted) showAppMessage(context, readableError(error), error: true);
    }
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: _load,
    child: _loading && _expenses.isEmpty && _error == null
        ? ListView(
            children: [
              SizedBox(height: 140),
              Center(child: CircularProgressIndicator()),
            ],
          )
        : ListView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
            children: [
              const Eyebrow('Provider workspace'),
              const SizedBox(height: 4),
              Text(
                'Expenses',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 3),
              const Text('Track repair-related costs in one place.'),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppTheme.panel,
                  border: Border.all(color: AppTheme.line),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        border: Border.all(color: AppTheme.line),
                      ),
                      child: const Icon(
                        Icons.payments_outlined,
                        color: AppTheme.acid,
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total recorded expenses',
                            style: TextStyle(
                              color: AppTheme.muted,
                              fontSize: 10,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '₱$_total',
                            style: const TextStyle(
                              color: AppTheme.aqua,
                              fontSize: 23,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${_expenses.length} records',
                      style: const TextStyle(
                        color: AppTheme.muted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () => _editExpense(),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add an expense'),
              ),
              if (_error != null) ...[
                const SizedBox(height: 14),
                Text(_error!, style: const TextStyle(color: Colors.red)),
                TextButton(onPressed: _load, child: const Text('Try again')),
              ],
              const SizedBox(height: 20),
              Text(
                'Expense history',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 11),
              if (_expenses.isEmpty && _error == null)
                const EmptyState(
                  title: 'No expenses recorded',
                  message:
                      'Materials, travel, and other costs will appear here.',
                  icon: Icons.receipt_long_outlined,
                )
              else
                ..._expenses.map(
                  (expense) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _ExpenseCard(
                      expense: expense,
                      onEdit: () => _editExpense(expense: expense),
                      onDelete: () => _deleteExpense(expense),
                    ),
                  ),
                ),
            ],
          ),
  );
}

class _ExpenseCard extends StatelessWidget {
  const _ExpenseCard({
    required this.expense,
    required this.onEdit,
    required this.onDelete,
  });

  final Map<String, dynamic> expense;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final date = DateTime.tryParse(expense['expense_date']?.toString() ?? '');
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(color: AppTheme.panelLight),
              child: const Icon(
                Icons.receipt_long_outlined,
                color: AppTheme.aqua,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    expense['title']?.toString() ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${expense['category_name'] ?? 'Uncategorized'} · ${date == null ? '' : DateFormat('MMM d, yyyy').format(date)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if ((expense['notes']?.toString().isNotEmpty ?? false)) ...[
                    const SizedBox(height: 4),
                    Text(
                      expense['notes'].toString(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 5),
                  Text(
                    '₱${expense['amount']}',
                    style: const TextStyle(
                      color: AppTheme.aqua,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (action) => action == 'edit' ? onEdit() : onDelete(),
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpenseEditor extends StatefulWidget {
  const _ExpenseEditor({required this.expense, required this.categories});

  final Map<String, dynamic>? expense;
  final List<Map<String, dynamic>> categories;

  @override
  State<_ExpenseEditor> createState() => _ExpenseEditorState();
}

class _ExpenseEditorState extends State<_ExpenseEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _amount;
  late final TextEditingController _notes;
  late DateTime _date;
  String? _categoryId;

  @override
  void initState() {
    super.initState();
    final expense = widget.expense;
    _title = TextEditingController(text: expense?['title']?.toString() ?? '');
    _amount = TextEditingController(text: expense?['amount']?.toString() ?? '');
    _notes = TextEditingController(text: expense?['notes']?.toString() ?? '');
    _date =
        DateTime.tryParse(expense?['expense_date']?.toString() ?? '') ??
        DateTime.now();
    final existingId = expense?['category_id']?.toString();
    _categoryId =
        widget.categories.any((item) => item['id'].toString() == existingId)
        ? existingId
        : null;
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.expense == null ? 'Add an expense' : 'Edit expense'),
    content: Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _title,
              maxLength: 150,
              decoration: const InputDecoration(labelText: 'Description'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a description.'
                  : null,
            ),
            const SizedBox(height: 9),
            TextFormField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Amount (PHP)',
                prefixText: '₱ ',
              ),
              validator: (value) {
                final amount = double.tryParse(value?.trim() ?? '');
                if (amount == null || amount <= 0 || amount > 99999999.99) {
                  return 'Enter a positive amount.';
                }
                final decimals = value!.split('.');
                return decimals.length > 1 && decimals.last.length > 2
                    ? 'Use at most 2 decimal places.'
                    : null;
              },
            ),
            const SizedBox(height: 9),
            DropdownButtonFormField<String?>(
              initialValue: _categoryId,
              decoration: const InputDecoration(labelText: 'Category'),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('Uncategorized'),
                ),
                ...widget.categories.map(
                  (category) => DropdownMenuItem<String?>(
                    value: category['id'].toString(),
                    child: Text(category['name']?.toString() ?? ''),
                  ),
                ),
              ],
              onChanged: (value) => setState(() => _categoryId = value),
            ),
            const SizedBox(height: 9),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Expense date'),
              subtitle: Text(DateFormat('MMMM d, yyyy').format(_date)),
              trailing: const Icon(Icons.calendar_today_outlined),
              onTap: _pickDate,
            ),
            TextFormField(
              controller: _notes,
              maxLength: 5000,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (!_formKey.currentState!.validate()) return;
          Navigator.pop(context, <String, dynamic>{
            'title': _title.text.trim(),
            'amount': _amount.text.trim(),
            'expense_date': DateFormat('yyyy-MM-dd').format(_date),
            'category_id': _categoryId,
            'notes': _notes.text.trim(),
          });
        },
        child: const Text('Save'),
      ),
    ],
  );

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (date != null) setState(() => _date = date);
  }
}

List<Map<String, dynamic>> _asMapList(dynamic value) {
  if (value is! List) return [];
  return value.map((item) => Map<String, dynamic>.from(item as Map)).toList();
}
