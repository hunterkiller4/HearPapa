import 'package:material_ui/material_ui.dart';
import 'package:giong_ba_ke/core/models/vocabulary_entry.dart';
import 'package:giong_ba_ke/widgets/shared_image_placeholder.dart';

class PictureStoryScreen extends StatelessWidget {
  const PictureStoryScreen({required this.entries, super.key});

  final List<VocabularyEntry> entries;

  @override
  Widget build(BuildContext context) {
    final pages = entries.take(4).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Chuyện tranh mẫu')),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 700;
            return GridView.builder(
              padding: const EdgeInsets.all(20),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: wide ? 2 : 1,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                mainAxisExtent: wide ? 280 : 300,
              ),
              itemCount: pages.length,
              itemBuilder: (context, index) {
                final entry = pages[index];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: const SharedImagePlaceholder(
                            label: 'Tranh mẫu đang cập nhật',
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          entry.sentences.first,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
      persistentFooterButtons: const [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'Nguyên mẫu minh họa; chưa nhận diện hay đọc ảnh.',
          ),
        ),
      ],
    );
  }
}
