import 'package:flutter/material.dart';

import '../../../core/services/password_service.dart';
import '../../../core/services/session_service.dart';
import '../../../repositories/user_repository.dart';

class ChangePasswordDialog extends StatefulWidget {
  const ChangePasswordDialog({super.key});

  @override
  State<ChangePasswordDialog> createState() =>
      _ChangePasswordDialogState();
}

class _ChangePasswordDialogState
    extends State<ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();

  final _currentController =
      TextEditingController();

  final _newController =
      TextEditingController();

  final _confirmController =
      TextEditingController();

  bool _saving = false;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final user =
        SessionService.instance.currentUser;

    if (user == null) return;

    final valid = PasswordService.verify(
      password: _currentController.text,
      passwordHash: user.passwordHash,
    );

    if (!valid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text("Current password is incorrect."),
        ),
      );
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      final updatedUser = user.copyWith(
        passwordHash: PasswordService.hash(
          _newController.text.trim(),
        ),
        updatedAt: DateTime.now(),
      );

      await UserRepository.instance.updateUser(
        updatedUser,
      );

      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Password changed successfully.",
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  Widget _passwordField(
    TextEditingController controller,
    String label,
  ) {
    return Padding(
      padding:
          const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        obscureText: true,
        decoration: InputDecoration(
          labelText: label,
          border:
              const OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null ||
              value.isEmpty) {
            return "$label is required";
          }

          if (label == "New Password" &&
              value.length < 4) {
            return "Password must be at least 4 characters.";
          }

          if (label ==
                  "Confirm Password" &&
              value != _newController.text) {
            return "Passwords do not match.";
          }

          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title:
          const Text("Change Password"),
      content: SizedBox(
        width: 450,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize:
                MainAxisSize.min,
            children: [
              _passwordField(
                _currentController,
                "Current Password",
              ),
              _passwordField(
                _newController,
                "New Password",
              ),
              _passwordField(
                _confirmController,
                "Confirm Password",
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving
              ? null
              : () => Navigator.pop(context),
          child:
              const Text("Cancel"),
        ),
        ElevatedButton.icon(
          onPressed:
              _saving ? null : _save,
          icon:
              const Icon(Icons.save),
          label: Text(
            _saving
                ? "Saving..."
                : "Save",
          ),
        ),
      ],
    );
  }
}