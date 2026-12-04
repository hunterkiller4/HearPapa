import 'package:material_ui/material_ui.dart';
import 'package:giong_ba_ke/features/home/presentation/home_screen.dart';
import 'package:giong_ba_ke/features/splash/presentation/splash_screen.dart';
import 'package:giong_ba_ke/features/topics/presentation/topic_screen.dart';
import 'package:giong_ba_ke/features/word_detail/presentation/word_detail_screen.dart';
import 'package:giong_ba_ke/features/sentence_builder/presentation/sentence_builder_screen.dart';
import 'package:giong_ba_ke/features/picture_story/presentation/picture_story_screen.dart';
import 'package:giong_ba_ke/core/models/vocabulary_entry.dart';
import 'package:giong_ba_ke/features/parent_dashboard/presentation/parent_gate_screen.dart';
import 'package:giong_ba_ke/features/parent_dashboard/presentation/parent_dashboard_screen.dart';

class AppRouter {
  const AppRouter._();

  static const splash = '/';
  static const home = '/home';
  static const topic = '/topic';
  static const wordDetail = '/word-detail';
  static const sentenceBuilder = '/sentence-builder';
  static const pictureStory = '/picture-story';
  static const parentGate = '/parent-gate';
  static const parentDashboard = '/parent-dashboard';

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SplashScreen(),
        );
      case home:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const HomeScreen(),
        );
      case topic:
        final topicId = settings.arguments as String?;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => TopicScreen(topicId: topicId),
        );
      case wordDetail:
        final arguments = settings.arguments as Map<String, dynamic>;
        final entries =
            (arguments['entries'] as List<VocabularyEntry>);
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => WordDetailScreen(
            entries: entries,
            initialIndex: arguments['initialIndex'] as int,
          ),
        );
      case sentenceBuilder:
        final arguments = settings.arguments as List<VocabularyEntry>;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => SentenceBuilderScreen(
            entries: arguments.cast(),
          ),
        );
      case pictureStory:
        final arguments = settings.arguments as List<VocabularyEntry>;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => PictureStoryScreen(
            entries: arguments.cast(),
          ),
        );
      case parentGate:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ParentGateScreen(),
        );
      case parentDashboard:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ParentDashboardScreen(),
        );
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const HomeScreen(),
        );
    }
  }
}
