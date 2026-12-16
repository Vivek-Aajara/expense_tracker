import 'package:expense_tracker/core/theme/material.dart';
import 'expenses/add_edit_expense_modal.dart';

class AddEditScreen extends StatelessWidget {
  const AddEditScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: AddEditExpenseModal(),
      ),
    );
  }
}
