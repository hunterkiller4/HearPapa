import 'package:material_ui/material_ui.dart';
import 'package:giong_ba_ke/core/config/app_router.dart';
import 'package:giong_ba_ke/core/data/topic_data.dart';
import 'package:giong_ba_ke/widgets/topic_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Giọng Ba Kể'),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: 'Khu vực cha mẹ',
            icon: const Icon(Icons.family_restroom),
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRouter.parentGate),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 700 ? 2 : 1;
            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  sliver: SliverToBoxAdapter(
                    child: Semantics(
                      header: true,
                      child: Text(
                        'Bé muốn khám phá chủ đề nào?',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(20),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final topic = TopicData.topics[index];
                        return TopicCard(
                          topic: topic,
                          onTap: () => Navigator.of(context).pushNamed(
                            AppRouter.topic,
                            arguments: topic.id,
                          ),
                        );
                      },
                      childCount: TopicData.topics.length,
                    ),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: constraints.maxWidth >= 700 ? 1.65 : 1.5,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
