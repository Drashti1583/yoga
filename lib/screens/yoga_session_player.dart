import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/yoga_session.dart';
import '../controllers/session_controller.dart';
import '../theme/app_theme.dart';

class YogaSessionPlayer extends StatelessWidget {
  final YogaSession session;
  const YogaSessionPlayer({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SessionController(session: session)..start(),
      child: const _PlayerView(),
    );
  }
}

class _PlayerView extends StatelessWidget {
  const _PlayerView();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<SessionController>();
    final cue = c.currentCue;
    final imageFile = c.session.assets.images[cue.imageRef] ?? c.session.assets.images.values.firstOrNull ?? '';
    final imageAsset = imageFile.isNotEmpty ? 'assets/images/$imageFile' : null;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(c.session.title),
        actions: [
          IconButton(
            icon: Icon(c.state == PlayerState.playing ? Icons.pause : Icons.play_arrow),
            onPressed: () => c.togglePlayPause(),
          ),
          IconButton(
            icon: const Icon(Icons.stop),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (imageAsset != null)
              Expanded(
                child: Center(
                  child: Image.asset(imageAsset, fit: BoxFit.contain, errorBuilder: (_, __, ___) {
                    return const Icon(Icons.image_not_supported, size: 120, color: Colors.grey);
                  }),
                ),
              )
            else
              const Expanded(child: SizedBox.shrink()),
            const SizedBox(height: 12),
            Text(
              cue.text,
              style: const TextStyle(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(value: c.progress),
            const SizedBox(height: 8),
            Text('${c.elapsedSecInStep}s / ${c.stepDuration}s'),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                FilledButton.tonal(
                  onPressed: c.previous,
                  child: const Icon(Icons.skip_previous),
                ),
                FilledButton(
                  onPressed: c.togglePlayPause,
                  child: Icon(c.state == PlayerState.playing ? Icons.pause : Icons.play_arrow),
                ),
                FilledButton.tonal(
                  onPressed: c.next,
                  child: const Icon(Icons.skip_next),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Small extension to avoid importing collection package
extension _FirstOrNull<E> on Iterable<E> {
  E? get firstOrNull => isEmpty ? null : first;
}
