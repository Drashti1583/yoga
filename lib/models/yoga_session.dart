import 'dart:convert';

/// Data models for JSON-driven session

class SessionMetadata {
  final String id;
  final String title;
  final String category;
  final int defaultLoopCount;
  final String tempo;
  SessionMetadata({
    required this.id,
    required this.title,
    required this.category,
    required this.defaultLoopCount,
    required this.tempo,
  });
  factory SessionMetadata.fromJson(Map<String, dynamic> j) => SessionMetadata(
    id: j['id'] ?? '',
    title: j['title'] ?? 'Yoga Session',
    category: j['category'] ?? 'general',
    defaultLoopCount: (j['defaultLoopCount'] ?? 1) as int,
    tempo: j['tempo'] ?? 'normal',
  );
}

class SessionAssets {
  final Map<String, String> images;
  final Map<String, String> audio;
  SessionAssets({required this.images, required this.audio});
  factory SessionAssets.fromJson(Map<String, dynamic> j) => SessionAssets(
    images: Map<String, String>.from(j['images'] ?? {}),
    audio: Map<String, String>.from(j['audio'] ?? {}),
  );
}

class ScriptCue {
  final String text;
  final int startSec;
  final int endSec;
  final String imageRef;
  ScriptCue({
    required this.text,
    required this.startSec,
    required this.endSec,
    required this.imageRef,
  });
  factory ScriptCue.fromJson(Map<String, dynamic> j) => ScriptCue(
    text: j['text'] ?? '',
    startSec: (j['startSec'] ?? 0) as int,
    endSec: (j['endSec'] ?? 0) as int,
    imageRef: j['imageRef'] ?? '',
  );
}

class SequenceStep {
  final String type; // 'segment' | 'loop'
  final String name;
  final String audioRef;
  final int durationSec;
  final String? iterationsRaw; // could be "{{loopCount}}"
  final bool loopable;
  final List<ScriptCue> script;
  SequenceStep({
    required this.type,
    required this.name,
    required this.audioRef,
    required this.durationSec,
    this.iterationsRaw,
    required this.loopable,
    required this.script,
  });
  factory SequenceStep.fromJson(Map<String, dynamic> j) => SequenceStep(
    type: j['type'] ?? 'segment',
    name: j['name'] ?? '',
    audioRef: j['audioRef'] ?? '',
    durationSec: (j['durationSec'] ?? 0) as int,
    iterationsRaw: j['iterations']?.toString(),
    loopable: (j['loopable'] ?? false) as bool,
    script: (j['script'] as List<dynamic>? ?? [])
        .map((e) => ScriptCue.fromJson(e))
        .toList(),
  );
}

class YogaSession {
  final SessionMetadata metadata;
  final SessionAssets assets;
  final List<SequenceStep> sequence;

  YogaSession({required this.metadata, required this.assets, required this.sequence});

  String get title => metadata.title;
  String get category => metadata.category;
  String get tempo => metadata.tempo;
  int get defaultLoopCount => metadata.defaultLoopCount;

  factory YogaSession.fromJson(Map<String, dynamic> j) => YogaSession(
    metadata: SessionMetadata.fromJson(j['metadata'] ?? {}),
    assets: SessionAssets.fromJson(j['assets'] ?? {}),
    sequence: (j['sequence'] as List<dynamic>? ?? [])
        .map((e) => SequenceStep.fromJson(e))
        .toList(),
  );

  static Future<YogaSession> fromAsset(String assetString) async {
    final Map<String, dynamic> j = json.decode(assetString);
    return YogaSession.fromJson(j);
  }
}
