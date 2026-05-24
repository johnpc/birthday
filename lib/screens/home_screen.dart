import 'package:flutter/material.dart';
import 'birthday_list_screen.dart';
import 'add_birthday_screen.dart';
import 'voice_button.dart';
import '../models/birthday.dart';
import '../services/birthday_storage.dart';
import '../services/voice_command.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _storage = BirthdayStorage();
  final _voiceService = VoiceCommandService();
  List<Birthday> _birthdays = [];

  @override
  void initState() {
    super.initState();
    _loadBirthdays();
    _voiceService.initialize();
  }

  Future<void> _loadBirthdays() async {
    final birthdays = await _storage.load();
    setState(() => _birthdays = birthdays);
  }

  Future<void> _addBirthday(Birthday birthday) async {
    setState(() => _birthdays.add(birthday));
    await _storage.save(_birthdays);
  }

  Future<void> _updateBirthday(Birthday birthday) async {
    setState(() {
      final index = _birthdays.indexWhere((b) => b.id == birthday.id);
      if (index != -1) _birthdays[index] = birthday;
    });
    await _storage.save(_birthdays);
  }

  Future<void> _deleteBirthday(String id) async {
    setState(() => _birthdays.removeWhere((b) => b.id == id));
    await _storage.save(_birthdays);
  }

  void _handleVoiceCommand(String transcript) {
    final intent = _voiceService.parseIntent(transcript);
    switch (intent) {
      case VoiceIntent.navigateByName:
        _navigateToList(SortMode.byName);
      case VoiceIntent.navigateByDate:
        _navigateToList(SortMode.byDate);
      case VoiceIntent.addBirthday:
        _navigateToAdd();
      default:
        _showTranscriptFeedback(transcript);
    }
  }

  void _showTranscriptFeedback(String transcript) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Heard: "$transcript"'), duration: const Duration(seconds: 2)),
    );
  }

  Future<void> _navigateToAdd() async {
    final result = await Navigator.push<Birthday>(
      context,
      MaterialPageRoute(
        builder: (_) => AddBirthdayScreen(voiceService: _voiceService),
      ),
    );
    if (result != null) await _addBirthday(result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Birthdays'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _navigateToAdd,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton(
              onPressed: () => _navigateToList(SortMode.byName),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 16.0),
                child: Text('By Name', style: TextStyle(fontSize: 18)),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _navigateToList(SortMode.byDate),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 16.0),
                child: Text('By Month/Day', style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: VoiceButton(
        voiceService: _voiceService,
        onTranscript: _handleVoiceCommand,
      ),
    );
  }

  void _navigateToList(SortMode sortMode) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BirthdayListScreen(
          birthdays: _birthdays,
          sortMode: sortMode,
          onUpdate: _updateBirthday,
          onDelete: _deleteBirthday,
          voiceService: _voiceService,
        ),
      ),
    );
  }
}
