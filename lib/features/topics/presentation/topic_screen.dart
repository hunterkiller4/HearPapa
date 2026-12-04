import 'package:material_ui/material_ui.dart';
import 'package:giong_ba_ke/core/data/topic_data.dart';
import 'package:giong_ba_ke/core/config/app_router.dart';
import 'package:giong_ba_ke/core/models/vocabulary_entry.dart';
import 'package:giong_ba_ke/data/vocabulary_repository.dart';
import 'package:giong_ba_ke/widgets/audio_button.dart';
import 'package:giong_ba_ke/widgets/shared_image_placeholder.dart';

class TopicScreen extends StatefulWidget {
  const TopicScreen({required this.topicId, super.key});

  final String? topicId;

  @override
  State<TopicScreen> createState() => _TopicScreenState();
}

class _TopicScreenState extends State<TopicScreen> {
  late final VocabularyRepository _repository;
  late final Future<List<VocabularyEntry>> _entriesFuture;

  @override
  void initState() {
    super.initState();
    _repository = VocabularyRepository();
    _entriesFuture = _repository.forTopic(widget.topicId ?? 'animals');
  }

  @override
  Widget build(BuildContext context) {
    final topic = TopicData.byId(widget.topicId ?? 'animals');

    return Scaffold(
      appBar: AppBar(
        title: Text(topic.title),
        actions: [
          IconButton(
            tooltip: 'Ghép câu',
            icon: const Icon(Icons.auto_stories),
            onPressed: () async {
              final entries = await _entriesFuture;
              if (!context.mounted) return;
              Navigator.of(context).pushNamed(
                AppRouter.sentenceBuilder,
                arguments: entries,
              );
            },
          ),
          IconButton(
            tooltip: 'Chuyện tranh',
            icon: const Icon(Icons.menu_book),
            onPressed: () async {
              final entries = await _entriesFuture;
              if (!context.mounted) return;
              Navigator.of(context).pushNamed(
                AppRouter.pictureStory,
                arguments: entries,
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<VocabularyEntry>>(
        future: _entriesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _ErrorState(message: snapshot.error.toString());
          }

          final entries = snapshot.data ?? const <VocabularyEntry>[];
          return LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 700;
              final preview = entries;
              return CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.all(20),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AspectRatio(
                            aspectRatio: 16 / 7,
                            child: SharedImagePlaceholder(),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            '${entries.length} từ trong chủ đề',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Âm thanh thực chưa được cung cấp.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 16),
                          const AudioButton(
                            enabled: false,
                            onPressed: null,
                          ),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    sliver: SliverGrid(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final entry = preview[index];
                          return Card(
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => Navigator.of(context).pushNamed(
                                AppRouter.wordDetail,
                                arguments: {
                                  'entries': entries,
                                  'initialIndex': index,
                                },
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        entry.word,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge,
                                      ),
                                    ),
                                    Text(
                                      entry.twoWordPhrases.first,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          Theme.of(context).textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                        childCount: preview.length,
                      ),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: wide ? 3 : 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        mainAxisExtent: 112,
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Semantics(
          liveRegion: true,
          child: Text(
            'Không thể tải nội dung từ vựng.\n$message',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ),
    );
  }
}
