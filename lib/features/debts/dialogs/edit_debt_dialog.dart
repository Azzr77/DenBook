import 'package:flutter/material.dart';

import '../../../core/services/debt_service.dart';
import '../../../models/debt.dart';

class EditDebtDialog extends StatefulWidget {
  final Debt debt;

  const EditDebtDialog({
    super.key,
    required this.debt,
  });

  @override
  State<EditDebtDialog> createState() =>
      _EditDebtDialogState();
}

class _EditDebtDialogState
    extends State<EditDebtDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController
      _descriptionController;

  late final TextEditingController
      _notesController;

  late DateTime _dueDate;

  bool _saving = false;

  @override
  void initState() {
    super.initState();

    _descriptionController =
        TextEditingController(
      text: widget.debt.description,
    );

    _notesController =
        TextEditingController(
      text: widget.debt.notes ?? '',
    );

    _dueDate = widget.debt.dueDate;
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _notesController.dispose();
    super.dispose();
  }
    Future<void> _pickDueDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (selected == null) return;

    setState(() {
      _dueDate = selected;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      final updatedDebt = widget.debt.copyWith(
        description: _descriptionController.text.trim(),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        dueDate: _dueDate,
      );

      await DebtService.instance.updateDebt(
        updatedDebt,
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString(),
          ),
        ),
      );

      setState(() {
        _saving = false;
      });
    }
  }
    @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Debt'),

      content: SizedBox(
        width: 500,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: widget.debt.reference,
                  enabled: false,
                  decoration: const InputDecoration(
                    labelText: 'Reference',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Description is required.';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  initialValue:
                      widget.debt.amount.toStringAsFixed(2),
                  enabled: false,
                  decoration: const InputDecoration(
                    labelText: 'Original Amount',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  initialValue:
                      widget.debt.balance.toStringAsFixed(2),
                  enabled: false,
                  decoration: const InputDecoration(
                    labelText: 'Outstanding Balance',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 16),

                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Due Date'),
                  subtitle: Text(
                    '${_dueDate.day}/${_dueDate.month}/${_dueDate.year}',
                  ),
                  trailing: const Icon(
                    Icons.calendar_month,
                  ),
                  onTap: _pickDueDate,
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _notesController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Notes',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
            actions: [
        TextButton(
          onPressed: _saving
              ? null
              : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton.icon(
          onPressed: _saving ? null : _save,
          icon: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              : const Icon(Icons.save),
          label: Text(
            _saving
                ? 'Saving...'
                : 'Save Changes',
          ),
        ),
      ],
    );
  }
}