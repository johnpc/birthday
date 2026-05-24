import 'package:flutter/material.dart';
import '../services/voice_command.dart';

class VoiceButton extends StatefulWidget {
  final VoiceCommandService voiceService;
  final void Function(String transcript) onTranscript;

  const VoiceButton({
    super.key,
    required this.voiceService,
    required this.onTranscript,
  });

  @override
  State<VoiceButton> createState() => _VoiceButtonState();
}

class _VoiceButtonState extends State<VoiceButton> {
  bool _isListening = false;

  Future<void> _toggleListening() async {
    if (_isListening) {
      await widget.voiceService.stopListening();
      setState(() => _isListening = false);
    } else {
      setState(() => _isListening = true);
      await widget.voiceService.startListening((transcript) {
        setState(() => _isListening = false);
        widget.onTranscript(transcript);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: _toggleListening,
      backgroundColor: _isListening ? Colors.red : null,
      child: Icon(_isListening ? Icons.mic : Icons.mic_none),
    );
  }
}
