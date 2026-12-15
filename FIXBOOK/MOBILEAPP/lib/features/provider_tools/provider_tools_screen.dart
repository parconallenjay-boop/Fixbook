import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';
import '../../core/session_controller.dart';
import '../../core/widgets.dart';
import '../categories/categories_screen.dart';
import '../expenses/expenses_screen.dart';

class ProviderToolsScreen extends StatelessWidget {
  const ProviderToolsScreen({super.key, required this.session});

  final SessionController session;

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Scaffold(
      appBar: AppBar(
        title: const BrandMark(compact: true),
        bottom: const TabBar(
          tabs: [
            Tab(icon: Icon(Icons.category_outlined), text: 'Categories'),
            Tab(icon: Icon(Icons.receipt_long_outlined), text: 'Expenses'),
          ],
          indicatorColor: AppTheme.aqua,
          labelColor: AppTheme.aqua,
        ),
      ),
      body: TabBarView(
        children: [
          CategoriesScreen(session: session),
          ExpensesScreen(session: session),
        ],
      ),
    ),
  );
}
