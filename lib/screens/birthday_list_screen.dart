import 'package:flutter/material.dart';
import '../models/birthday.dart';
import '../services/voice_command.dart';
import 'edit_birthday_screen.dart';
import 'voice_button.dart';

enum SortMode { byName, byDate }

class BirthdayListScreen extends StatefulWidget {
  final List<Birthday> birthdays;
  final SortMode sortMode;
  final Future<void> Function(Birthday) onUpdate;
  final Future<void> Function(String) onDelete;
  final VoiceCommandService? voiceService;

  const BirthdayListScreen({
    super.key,
    required this.birthdays,
    required this.sortMode,
    required this.onUpdate,
    required this.onDelete,
    this.voiceService,
  });

  @override
  State<BirthdayListScreen> createState() => _BirthdayListScreenState();
}

class _BirthdayListScreenState extends State<BirthdayListScreen> {
  late List<Birthday> _birthdays;

  @override
  void initState() {
    super.initState();
    _birthdays = List<Birthday>.from(widget.birthdays);
  }

  List<Birthday> get _sorted {
    final list = List<Birthday>.from(_birthdays);
    switch (widget.sortMode) {
      case SortMode.byName:
        list.sort((a, b) =>
            a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()));
      case SortMode.byDate:
        list.sort((a, b) {
          final monthCompare = a.month.compareTo(b.month);
          if (monthCompare != 0) return monthCompare;
          return a.day.compareTo(b.day);
        });
    }
    return list;
  }

  String get _title {
    switch (widget.sortMode) {
      case SortMode.byName:
        return 'Birthdays — By Name';
      case SortMode.byDate:
        return 'Birthdays — By Month/Day';
    }
  }

  void _handleVoiceCommand(String transcript) {
    final intent = widget.voiceService!.parseIntent(transcript);
    switch (intent) {
      case VoiceIntent.goBack:
        Navigator.pop(context);
      case VoiceIntent.edit:
        _voiceEditByName(transcript);
      case VoiceIntent.delete:
        _voiceDeleteByName(transcript);
      default:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Heard: "$transcript"'), duration: const Duration(seconds: 2)),
        );
    }
  }

  void _voiceEditByName(String transcript) {
    final birthday = _findByTranscript(transcript);
    if (birthday != null) {
      _editBirthday(birthday);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not find that person')),
      );
    }
  }

  void _voiceDeleteByName(String transcript) {
    final birthday = _findByTranscript(transcript);
    if (birthday != null) {
      _confirmDelete(birthday);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not find that person')),
      );
    }
  }

  Birthday? _findByTranscript(String transcript) {
    final lower = transcript.toLowerCase();
    for (final b in _birthdays) {
      if (lower.contains(b.firstName.toLowerCase()) ||
          lower.contains(b.lastName.toLowerCase()) ||
          lower.contains(b.fullName.toLowerCase())) {
        return b;
      }
    }
    return null;
  }

  Future<void> _editBirthday(Birthday birthday) async {
    final result = await Navigator.push<Birthday>(
      context,
      MaterialPageRoute(
        builder: (_) => EditBirthdayScreen(
          birthday: birthday,
          voiceService: widget.voiceService,
        ),
      ),
    );
    if (result != null) {
      await widget.onUpdate(result);
      setState(() {
        final index = _birthdays.indexWhere((b) => b.id == result.id);
        if (index != -1) _birthdays[index] = result;
      });
    }
  }

  Future<void> _confirmDelete(Birthday birthday) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Birthday'),
        content: Text('Remove ${birthday.fullName}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.onDelete(birthday.id);
      setState(() => _birthdays.removeWhere((b) => b.id == birthday.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final sorted = _sorted;

    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
      ),
      body: sorted.isEmpty
          ? const Center(child: Text('No birthdays yet. Add one!'))
          : ListView.builder(
              itemCount: sorted.length,
              itemBuilder: (context, index) {
                final birthday = sorted[index];
                return _BirthdayTile(
                  birthday: birthday,
                  sortMode: widget.sortMode,
                  onEdit: () => _editBirthday(birthday),
                  onDelete: () => _confirmDelete(birthday),
                );
              },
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

class _BirthdayTile extends StatelessWidget {
  final Birthday birthday;
  final SortMode sortMode;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _BirthdayTile({
    required this.birthday,
    required this.sortMode,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final leading =
        sortMode == SortMode.byName ? birthday.fullName : birthday.dateString;
    final trailing =
        sortMode == SortMode.byName ? birthday.dateString : birthday.fullName;

    return ListTile(
      title: Text(leading),
      subtitle: Text(trailing),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(icon: const Icon(Icons.edit), onPressed: onEdit),
          IconButton(icon: const Icon(Icons.delete), onPressed: onDelete),
        ],
      ),
    );
  }
}
