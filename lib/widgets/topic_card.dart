import 'package:material_ui/material_ui.dart';
import 'package:giong_ba_ke/core/models/topic.dart';

class TopicCard extends StatelessWidget {
  const TopicCard({
    required this.topic,
    required this.onTap,
    super.key,
  });

  final Topic topic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final topicColor = Color(topic.color);

    return Semantics(
      button: true,
      label: '${topic.title}. ${topic.subtitle}',
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: topicColor,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(_iconFor(topic.icon),
                      size: 32, color: const Color(0xFF24324A)),
                ),
                const Spacer(),
                Text(
                  topic.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  topic.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF627087),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _iconFor(TopicIcon icon) {
    switch (icon) {
      case TopicIcon.pets:
        return Icons.pets;
      case TopicIcon.restaurant:
        return Icons.restaurant;
      case TopicIcon.palette:
        return Icons.palette;
      case TopicIcon.family:
        return Icons.family_restroom;
    }
  }
}
