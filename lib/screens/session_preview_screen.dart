// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import '../models/yoga_session.dart';
import '../theme/app_theme.dart';
import 'yoga_session_player.dart';

class SessionPreviewScreen extends StatelessWidget {
  final YogaSession session;
  const SessionPreviewScreen({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(session.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(session.category, style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 6),
          Text('Tempo: ${session.tempo} • Default Loops: ${session.defaultLoopCount}'),
          const SizedBox(height: 12),
          const Divider(),
          const Text('Sequence', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...session.sequence.map((step) => Card(
            child: ListTile(
              title: Text(step.name),
              subtitle: Text('${step.type} • ${step.durationSec}s'
                  '${step.type == 'loop' ? ' • loops: ${session.defaultLoopCount}' : ''}'),
            ),
          )),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => YogaSessionPlayer(session: session),
              ));
            },
            icon: const Icon(Icons.play_arrow),
            label: const Text('Start Session'),
          ),
        ],
      ),
    );
  }
}
