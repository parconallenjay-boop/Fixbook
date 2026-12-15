import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';
import '../../core/session_controller.dart';
import '../../core/widgets.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key, required this.session});

  final SessionController session;

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  List<Map<String, dynamic>> _categories = [];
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
      final response = await widget.session.api.get('/services');
      if (mounted) {
        setState(() {
          _categories = (response as List)
              .map((item) => Map<String, dynamic>.from(item as Map))
              .toList();
        });
      }
    } catch (error) {
      if (mounted) setState(() => _error = readableError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _editCategory({Map<String, dynamic>? category}) async {
    final controller = TextEditingController(
      text: category?['name']?.toString() ?? '',
    );
    final formKey = GlobalKey<FormState>();
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          category == null ? 'Add service category' : 'Rename category',
        ),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            maxLength: 100,
            decoration: const InputDecoration(labelText: 'Category name'),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Enter a category name.'
                : null,
            onFieldSubmitted: (_) {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, controller.text.trim());
              }
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, controller.text.trim());
              }
            },
            child: Text(category == null ? 'Add category' : 'Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value == null || !mounted) return;
    try {
      if (category == null) {
        await widget.session.api.post('/services', body: {'name': value});
      } else {
        await widget.session.api.put(
          '/services/${category['id']}',
          body: {'name': value},
        );
      }
      if (!mounted) return;
      showAppMessage(
        context,
        category == null ? 'Category added.' : 'Category updated.',
      );
      await _load();
    } catch (error) {
      if (mounted) showAppMessage(context, readableError(error), error: true);
    }
  }

  Future<void> _deleteCategory(Map<String, dynamic> category) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete category?'),
        content: Text(
          'Delete "${category['name']}"? Categories in use by providers cannot be removed.',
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
      await widget.session.api.delete('/services/${category['id']}');
      if (!mounted) return;
      showAppMessage(context, 'Category deleted.');
      await _load();
    } catch (error) {
      if (mounted) showAppMessage(context, readableError(error), error: true);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
        child: Row(
          children: [
            const Expanded(child: _CategoryHeading()),
            IconButton.filled(
              tooltip: 'Add category',
              onPressed: () => _editCategory(),
              icon: const Icon(Icons.add_rounded),
            ),
          ],
        ),
      ),
      Expanded(
        child: RefreshIndicator(
          onRefresh: _load,
          child: _loading && _categories.isEmpty
              ? ListView(
                  children: [
                    SizedBox(height: 130),
                    Center(child: CircularProgressIndicator()),
                  ],
                )
              : _error != null
              ? ListView(
                  padding: const EdgeInsets.all(22),
                  children: [
                    EmptyState(
                      title: 'Categories unavailable',
                      message: _error!,
                      icon: Icons.cloud_off_outlined,
                    ),
                    OutlinedButton(
                      onPressed: _load,
                      child: const Text('Try again'),
                    ),
                  ],
                )
              : _categories.isEmpty
              ? ListView(
                  children: [
                    EmptyState(
                      title: 'No categories yet',
                      message: 'Add a category to organize your services.',
                      icon: Icons.category_outlined,
                    ),
                  ],
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
                  itemCount: _categories.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 9),
                  itemBuilder: (context, index) {
                    final category = _categories[index];
                    return Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: AppTheme.panelLight,
                          child: Icon(
                            Icons.build_outlined,
                            color: AppTheme.aqua,
                          ),
                        ),
                        title: Text(
                          category['name']?.toString() ?? '',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text('Category #${category['id']}'),
                        trailing: PopupMenuButton<String>(
                          onSelected: (action) {
                            if (action == 'edit') {
                              _editCategory(category: category);
                            } else {
                              _deleteCategory(category);
                            }
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(value: 'edit', child: Text('Rename')),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('Delete'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    ],
  );
}

class _CategoryHeading extends StatelessWidget {
  const _CategoryHeading();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Eyebrow('Service catalog'),
      SizedBox(height: 4),
      Text(
        'Categories',
        style: TextStyle(
          color: AppTheme.ink,
          fontSize: 28,
          fontWeight: FontWeight.w600,
          letterSpacing: -1,
        ),
      ),
      SizedBox(height: 3),
      Text(
        'Manage the services customers can book.',
        style: TextStyle(color: AppTheme.muted, fontSize: 11),
      ),
    ],
  );
}
