import 'package:flutter/material.dart';
import '../models/birthday.dart';
import '../services/voice_command.dart';
import 'voice_button.dart';

const _monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

class EditBirthdayScreen extends StatefulWidget {
  final Birthday birthday;
  final VoiceCommandService? voiceService;

  const EditBirthdayScreen({
    super.key,
    required this.birthday,
    this.voiceService,
  });

  @override
  State<EditBirthdayScreen> createState() => _EditBirthdayScreenState();
}

class _EditBirthdayScreenState extends State<EditBirthdayScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _dayController;
  late final TextEditingController _yearController;
  late int? _selectedMonth;

  @override
  void initState() {
    super.initState();
    _firstNameController =
        TextEditingController(text: widget.birthday.firstName);
    _lastNameController =
        TextEditingController(text: widget.birthday.lastName);
    _dayController =
        TextEditingController(text: widget.birthday.day.toString());
    _yearController =
        TextEditingController(text: widget.birthday.year?.toString() ?? '');
    _selectedMonth = widget.birthday.month;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _dayController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  void _handleVoiceCommand(String transcript) {
    final intent = widget.voiceService!.parseIntent(transcript);

    if (intent == VoiceIntent.submit) {
      _submit();
      return;
    }
    if (intent == VoiceIntent.goBack) {
      Navigator.pop(context);
      return;
    }

    final parsed = widget.voiceService!.parseBirthdayFromSpeech(transcript);
    if (parsed != null) {
      setState(() {
        if (parsed.firstName != null) _firstNameController.text = parsed.firstName!;
        if (parsed.lastName != null) _lastNameController.text = parsed.lastName!;
        if (parsed.month != null) _selectedMonth = parsed.month;
        if (parsed.day != null) _dayController.text = parsed.day.toString();
        if (parsed.year != null) _yearController.text = parsed.year.toString();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Updated from: "$transcript"'), duration: const Duration(seconds: 2)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Heard: "$transcript"'), duration: const Duration(seconds: 2)),
      );
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final updated = widget.birthday.copyWith(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      month: _selectedMonth,
      day: int.parse(_dayController.text.trim()),
      year: _yearController.text.trim().isEmpty
          ? null
          : int.parse(_yearController.text.trim()),
      clearYear: _yearController.text.trim().isEmpty,
    );

    Navigator.pop(context, updated);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Birthday'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _firstNameController,
                decoration: const InputDecoration(labelText: 'First Name'),
                textCapitalization: TextCapitalization.words,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _lastNameController,
                decoration: const InputDecoration(labelText: 'Last Name'),
                textCapitalization: TextCapitalization.words,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                key: ValueKey(_selectedMonth),
                initialValue: _selectedMonth,
                decoration: const InputDecoration(labelText: 'Month'),
                items: List.generate(12, (i) => DropdownMenuItem(
                  value: i + 1,
                  child: Text(_monthNames[i]),
                )),
                onChanged: (v) => setState(() => _selectedMonth = v),
                validator: (v) => v == null ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _dayController,
                decoration: const InputDecoration(labelText: 'Day (1-31)'),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Required';
                  final n = int.tryParse(v.trim());
                  if (n == null || n < 1 || n > 31) return 'Enter 1-31';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _yearController,
                decoration:
                    const InputDecoration(labelText: 'Year (optional)'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _submit,
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14.0),
                  child: Text('Save', style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: widget.voiceService != null
          ? VoiceButton(
              voiceService: widget.voiceService!,
              onTranscript: _handleVoiceCommand,
            )
          : null,
    );
  }
}
