import 'package:material_ui/material_ui.dart';
import 'package:giong_ba_ke/core/models/vocabulary_entry.dart';
import 'package:giong_ba_ke/widgets/audio_button.dart';

class SentenceBuilderScreen extends StatefulWidget {
  const SentenceBuilderScreen({required this.entries, super.key});

  final List<VocabularyEntry> entries;

  @override
  State<SentenceBuilderScreen> createState() =>
      _SentenceBuilderScreenState();
}

class _SentenceBuilderScreenState extends State<SentenceBuilderScreen> {
  final List<String> _selected = [];

  void _toggle(String value) {
    setState(() {
      if (_selected.contains(value)) {
        _selected.remove(value);
      } else {
        _selected.add(value);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final sentence = _selected.join(' ');
    final words = widget.entries
        .take(12)
        .map((entry) => entry.twoWordPhrases.first)
        .toSet()
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ghép câu nhẹ nhàng'),
        actions: [
          TextButton(
            onPressed: _selected.isEmpty
                ? null
                : () => setState(_selected.clear),
            child: const Text('Làm lại'),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bé chọn từ rồi ghép thành câu.',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 96),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF0FF),
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.centerLeft,
                child: Text(
                  sentence.isEmpty ? 'Chọn các từ ở dưới' : '$sentence.',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final word in words)
                    FilterChip(
                      label: Text(word),
                      selected: _selected.contains(word),
                      onSelected: (_) => _toggle(word),
                      side: const BorderSide(color: Color(0xFFE7EAF0)),
                      showCheckmark: false,
                    ),
                ],
              ),
              const SizedBox(height: 24),
              const AudioButton(
                enabled: false,
                label: 'Nghe mẫu',
                onPressed: null,
              ),
              const SizedBox(height: 8),
              Text(
                'Mẫu đọc chưa được cung cấp.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
