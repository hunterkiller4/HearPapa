class Topic {
  const Topic({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final String id;
  final String title;
  final String subtitle;
  final TopicIcon icon;
  final int color;
}

enum TopicIcon { pets, restaurant, palette, family }
