import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

enum VoiceIntent {
  navigateByName,
  navigateByDate,
  addBirthday,
  submit,
  goBack,
  delete,
  edit,
  unknown,
}

class ParsedBirthday {
  final String? firstName;
  final String? lastName;
  final int? month;
  final int? day;
  final int? year;

  ParsedBirthday({this.firstName, this.lastName, this.month, this.day, this.year});
}

class VoiceCommandService {
  final SpeechToText _speech = SpeechToText();
  bool _isAvailable = false;

  bool get isListening => _speech.isListening;

  Future<bool> initialize() async {
    _isAvailable = await _speech.initialize();
    return _isAvailable;
  }

  Future<void> startListening(void Function(String transcript) onResult) async {
    if (!_isAvailable) return;
    await _speech.listen(
      onResult: (SpeechRecognitionResult result) {
        if (result.finalResult) {
          onResult(result.recognizedWords);
        }
      },
      listenOptions: SpeechListenOptions(
        listenMode: ListenMode.dictation,
        pauseFor: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> stopListening() async {
    await _speech.stop();
  }

  VoiceIntent parseIntent(String transcript) {
    final lower = transcript.toLowerCase().trim();

    if (lower.contains('by name') || lower.contains('name list')) {
      return VoiceIntent.navigateByName;
    }
    if (lower.contains('by month') || lower.contains('by date') || lower.contains('by day')) {
      return VoiceIntent.navigateByDate;
    }
    if (lower.contains('add birthday') || lower.contains('add a birthday') || lower.contains('new birthday')) {
      return VoiceIntent.addBirthday;
    }
    if (lower.contains('submit') || lower.contains('save') || lower.contains('done')) {
      return VoiceIntent.submit;
    }
    if (lower.contains('go back') || lower.contains('back') || lower.contains('return')) {
      return VoiceIntent.goBack;
    }
    if (lower.contains('delete') || lower.contains('remove')) {
      return VoiceIntent.delete;
    }
    if (lower.contains('edit') || lower.contains('change') || lower.contains('modify')) {
      return VoiceIntent.edit;
    }

    return VoiceIntent.unknown;
  }

  ParsedBirthday? parseBirthdayFromSpeech(String transcript) {
    final lower = transcript.toLowerCase().trim();

    final monthNames = {
      'january': 1, 'february': 2, 'march': 3, 'april': 4,
      'may': 5, 'june': 6, 'july': 7, 'august': 8,
      'september': 9, 'october': 10, 'november': 11, 'december': 12,
    };

    int? month;
    int? day;
    int? year;

    for (final entry in monthNames.entries) {
      if (lower.contains(entry.key)) {
        month = entry.value;
        break;
      }
    }

    final numbers = RegExp(r'\b(\d+)\b').allMatches(lower).map((m) => int.parse(m.group(1)!)).toList();

    if (month != null && numbers.isNotEmpty) {
      day = numbers.firstWhere((n) => n >= 1 && n <= 31, orElse: () => 0);
      if (day == 0) day = null;

      final yearCandidates = numbers.where((n) => n > 1900 && n < 2100).toList();
      if (yearCandidates.isNotEmpty) year = yearCandidates.first;
    } else if (numbers.length >= 2) {
      month = numbers[0] <= 12 ? numbers[0] : null;
      day = numbers.length > 1 ? numbers[1] : null;
      if (numbers.length > 2 && numbers[2] > 1900) year = numbers[2];
    } else if (numbers.length == 1) {
      final n = numbers[0];
      final parsed = _splitCompactDate(n);
      if (parsed != null) {
        month = parsed.$1;
        day = parsed.$2;
      }
    }

    final words = transcript.trim().split(RegExp(r'\s+'));
    String? firstName;
    String? lastName;

    final nonDateWords = words.where((w) {
      final wLower = w.toLowerCase();
      if (monthNames.containsKey(wLower)) return false;
      if (RegExp(r'^\d+$').hasMatch(w)) return false;
      if (['birthday', 'add', 'new', 'a', 'the', 'for', 'born', 'on', 'in', 'of'].contains(wLower)) return false;
      return true;
    }).toList();

    if (nonDateWords.isNotEmpty) {
      firstName = nonDateWords[0];
      if (nonDateWords.length > 1) lastName = nonDateWords[1];
    }

    if (firstName == null && month == null) return null;

    return ParsedBirthday(
      firstName: firstName,
      lastName: lastName,
      month: month,
      day: day,
      year: year,
    );
  }

  (int, int)? _splitCompactDate(int n) {
    final s = n.toString();
    if (s.length == 3) {
      // e.g. 517 -> month 5, day 17
      final m = int.parse(s.substring(0, 1));
      final d = int.parse(s.substring(1));
      if (m >= 1 && m <= 9 && d >= 1 && d <= 31) return (m, d);
    } else if (s.length == 4) {
      // Try 2-digit month first: e.g. 1214 -> month 12, day 14
      final m2 = int.parse(s.substring(0, 2));
      final d2 = int.parse(s.substring(2));
      if (m2 >= 1 && m2 <= 12 && d2 >= 1 && d2 <= 31) return (m2, d2);
      // Try 1-digit month: e.g. 1017 could also be month 1, day 017 (unlikely)
      final m1 = int.parse(s.substring(0, 1));
      final d1 = int.parse(s.substring(1));
      if (m1 >= 1 && m1 <= 9 && d1 >= 1 && d1 <= 31) return (m1, d1);
    }
    return null;
  }
}
