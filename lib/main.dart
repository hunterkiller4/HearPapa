import 'package:material_ui/material_ui.dart';
import 'package:giong_ba_ke/core/config/app_router.dart';
import 'package:giong_ba_ke/core/theme/app_theme.dart';
import 'package:giong_ba_ke/services/audio_service.dart';
import 'package:giong_ba_ke/widgets/audio_scope.dart';
import 'package:giong_ba_ke/services/local_database.dart';
import 'package:giong_ba_ke/widgets/database_scope.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> with WidgetsBindingObserver {
  final _audioService = AudioService();
  final _database = LocalDatabase();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _audioService.initialize();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (AudioLifecyclePolicy.shouldStopForLifecycleChange(state)) {
      _audioService.stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _audioService.dispose();
    _database.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DatabaseScope(
      database: _database,
      child: AudioScope(
        service: _audioService,
        child: MaterialApp(
          title: 'Giọng Ba Kể',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          initialRoute: AppRouter.splash,
          onGenerateRoute: AppRouter.onGenerateRoute,
        ),
      ),
    );
  }
}
