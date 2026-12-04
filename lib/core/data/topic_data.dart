import 'package:giong_ba_ke/core/models/topic.dart';

class TopicData {
  const TopicData._();

  static const topics = <Topic>[
    Topic(
      id: 'animals',
      title: 'Động vật',
      subtitle: 'Con vật đáng yêu',
      icon: TopicIcon.pets,
      color: 0xFF75C9B7,
    ),
    Topic(
      id: 'food',
      title: 'Đồ ăn & đồ uống',
      subtitle: 'Đồ ngon mỗi ngày',
      icon: TopicIcon.restaurant,
      color: 0xFFFFBFA0,
    ),
    Topic(
      id: 'shapes',
      title: 'Màu sắc & hình học',
      subtitle: 'Nhận biết quanh bé',
      icon: TopicIcon.palette,
      color: 0xFFB6A4F5,
    ),
    Topic(
      id: 'family',
      title: 'Gia đình & đồ vật',
      subtitle: 'Người thân và đồ chơi',
      icon: TopicIcon.family,
      color: 0xFFFFDA77,
    ),
  ];

  static Topic byId(String id) =>
      topics.firstWhere((topic) => topic.id == id, orElse: () => topics.first);
}
