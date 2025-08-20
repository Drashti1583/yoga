import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'dart:convert';
import '../models/yoga_session.dart';
import '../theme/app_theme.dart';
import 'session_preview_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  YogaSession? _session;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final raw = await rootBundle.loadString('assets/yoga_session.json');
      final jsonMap = json.decode(raw) as Map<String, dynamic>;
      _session = YogaSession.fromJson(jsonMap);
    } catch (e) {
      _error = e.toString();
    } finally {
      setState(() { _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(title: const Text('Modular Yoga')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _buildError()
              : _buildContent(),
    );
  }

  Widget _buildError() => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.error, color: Colors.red, size: 48),
        const SizedBox(height: 8),
        Text(_error ?? 'Error'),
        const SizedBox(height: 8),
        FilledButton(onPressed: _load, child: const Text('Retry')),
      ],
    ),
  );

  Widget _buildContent() {
    final s = _session!;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('${s.category} • tempo: ${s.tempo} • loops: ${s.defaultLoopCount}'),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.self_improvement),
              title: const Text('Preview Session'),
              subtitle: Text('Steps: ${s.sequence.length}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => SessionPreviewScreen(session: s),
                ));
              },
            ),
          ),
        ],
      ),
    );
  }
}
