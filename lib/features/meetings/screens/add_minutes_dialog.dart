import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/meeting_provider.dart';

class AddMinutesDialog extends StatefulWidget {
  final String meetingId;

  const AddMinutesDialog({super.key, required this.meetingId});

  @override
  State<AddMinutesDialog> createState() => _AddMinutesDialogState();
}

class _AddMinutesDialogState extends State<AddMinutesDialog> {
  final _formKey = GlobalKey<FormState>();
  final _minutesController = TextEditingController();

  @override
  void dispose() {
    _minutesController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      context.read<MeetingProvider>().addMinutes(
            widget.meetingId,
            _minutesController.text,
          );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Minutes'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _minutesController,
                decoration: const InputDecoration(labelText: 'Minutes Content'),
                maxLines: 10,
                validator: (value) =>
                    value!.isEmpty ? 'Please enter minutes' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
