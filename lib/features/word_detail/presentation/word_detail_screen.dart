import 'package:material_ui/material_ui.dart';
import 'package:giong_ba_ke/core/models/vocabulary_entry.dart';
import 'package:giong_ba_ke/widgets/audio_button.dart';
import 'package:giong_ba_ke/widgets/shared_image_placeholder.dart';
import 'package:giong_ba_ke/data/vocabulary_repository.dart';
import 'package:giong_ba_ke/widgets/audio_scope.dart';

class WordDetailScreen extends StatefulWidget {
  const WordDetailScreen({
    required this.entries,
    required this.initialIndex,
    super.key,
  });

  final List<VocabularyEntry> entries;
  final int initialIndex;

  @override
  State<WordDetailScreen> createState() => _WordDetailScreenState();
}

class _WordDetailScreenState extends State<WordDetailScreen> {
  late int _index;
  late final Future<bool> _audioAvailable;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, widget.entries.length - 1);
    _audioAvailable =
        VocabularyRepository().isPlaceholderAudioAvailable();
  }

  void _move(int offset) {
    final next = (_index + offset).clamp(0, widget.entries.length - 1);
    if (next != _index) setState(() => _index = next);
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entries[_index];

    return Scaffold(
      appBar: AppBar(title: Text(entry.word)),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 700;
            final details = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.word, style: Theme.of(context).textTheme.headlineLarge),
                const SizedBox(height: 16),
                Text('Hai từ', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                for (final phrase in entry.twoWordPhrases)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text('• $phrase',
                        style: Theme.of(context).textTheme.bodyLarge),
                  ),
                const SizedBox(height: 10),
                Text('Ba từ', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                for (final phrase in entry.threeWordPhrases)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text('• $phrase',
                        style: Theme.of(context).textTheme.bodyLarge),
                  ),
                const SizedBox(height: 10),
                Text('Cùng bé nói',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                for (final sentence in entry.sentences)
                  Text(sentence,
                      style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Gợi ý cha mẹ: ${entry.parentPrompt}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FutureBuilder<bool>(
                  future: _audioAvailable,
                  builder: (context, snapshot) {
                    final available = snapshot.data ?? false;
                    return AudioButton(
                      enabled: available,
                      label: 'Nghe âm thanh',
                      mediaStatusLabel: available
                          ? 'Âm thanh từ bộ nhớ thiết bị.'
                          : 'Chưa có âm thanh thực.',
                      onPressed: available
                          ? () async {
                              final played = await AudioScope.of(context)
                                  .playAsset(entry.audioReference);
                              if (!context.mounted) return;
                              if (!played) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Không thể phát âm thanh. Tệp thiếu hoặc lỗi.',
                                    ),
                                  ),
                                );
                              }
                            }
                          : null,
                    );
                  },
                ),
              ],
            );

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Expanded(
                              child: AspectRatio(
                                aspectRatio: 4 / 3,
                                child: SharedImagePlaceholder(),
                              ),
                            ),
                            const SizedBox(width: 24),
                            Expanded(child: details),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const AspectRatio(
                              aspectRatio: 4 / 3,
                              child: SharedImagePlaceholder(),
                            ),
                            const SizedBox(height: 20),
                            details,
                          ],
                        ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _index > 0 ? () => _move(-1) : null,
                          icon: const Icon(Icons.arrow_back),
                          label: const Text('Từ trước'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed:
                              _index < widget.entries.length - 1
                                  ? () => _move(1)
                                  : null,
                          icon: const Icon(Icons.arrow_forward),
                          label: const Text('Từ sau'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
