import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/material.dart';

abstract class AiService {
  Future<String> ask(String prompt);
}

class GeminiService implements AiService {
  
  static const _modelName = 'gemini-3.5-flash-lite';

  final _model =
      FirebaseAI.googleAI().generativeModel(model: _modelName);

  @override
  Future<String> ask(String prompt) async {
    final response = await _model
        .generateContent([Content.text(prompt)])
        .timeout(const Duration(seconds: 20));
    return response.text ?? 'No answer returned.';
  }
}

class AiPage extends StatefulWidget {
  const AiPage({super.key, AiService? service})
      : service = service ?? null;

  final AiService? service;

  @override
  State<AiPage> createState() => _AiPageState();
}

class _AiPageState extends State<AiPage> {
  late final AiService _service = widget.service ?? GeminiService();
  final _controller = TextEditingController(
    text: 'Suggest 3 things to do near a hotel in Kuching.',
  );
  bool _loading = false;
  String? _answer;
  String? _error;

  Future<void> _ask() async {
    final prompt = _controller.text.trim();
    if (prompt.isEmpty) {
      setState(() => _error = 'Please type a question.');
      return;
    }
    setState(() {
      _loading = true;
      _answer = null;
      _error = null;
    });
    try {
      final text = await _service.ask(prompt);
      setState(() => _answer = text);
    } on TimeoutException {
      setState(() => _error = 'The request took too long. Try again.');
    } catch (e) {
      setState(() => _error = 'Something went wrong: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ask Gemini')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Your question',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _loading ? null : _ask,
              child: const Text('Ask'),
            ),
            const SizedBox(height: 16),
            if (_loading) const Center(child: CircularProgressIndicator()),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
            if (_answer != null)
              Expanded(child: SingleChildScrollView(child: Text(_answer!))),
          ],
        ),
      ),
    );
  }
}