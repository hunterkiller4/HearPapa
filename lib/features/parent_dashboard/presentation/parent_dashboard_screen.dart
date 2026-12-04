import 'package:material_ui/material_ui.dart';
import 'package:giong_ba_ke/core/data/topic_data.dart';
import 'package:giong_ba_ke/core/models/local_models.dart';
import 'package:giong_ba_ke/data/vocabulary_repository.dart';
import 'package:giong_ba_ke/core/models/vocabulary_entry.dart';
import 'package:giong_ba_ke/services/audio_service.dart';
import 'package:giong_ba_ke/widgets/audio_scope.dart';
import 'package:giong_ba_ke/widgets/database_scope.dart';

class ParentDashboardScreen extends StatefulWidget {
  const ParentDashboardScreen({
    this.initialSettings,
    super.key,
  });

  final AppSettings? initialSettings;

  @override
  State<ParentDashboardScreen> createState() =>
      _ParentDashboardScreenState();
}

class _ParentDashboardScreenState extends State<ParentDashboardScreen> {
  AppSettings? _settings;
  List<WordProgress> _history = const [];
  bool _mediaAvailable = false;
  bool _autoplayRunning = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _settings = widget.initialSettings;
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    try {
      final database = DatabaseScope.of(context);
      final settings = await database.getAppSettings();
      final history = await database.getAllWordProgress();
      final mediaAvailable =
          await VocabularyRepository().isPlaceholderAudioAvailable();
      if (!mounted) return;
      setState(() {
        _settings = settings;
        _history = history;
        _mediaAvailable = mediaAvailable;
      });
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _error = 'Không thể tải dữ liệu cục bộ. Không có dữ liệu nào bị xóa.',
      );
    }
  }

  Future<void> _save(AppSettings settings) async {
    setState(() => _settings = settings);
    await DatabaseScope.of(context).saveAppSettings(settings);
  }

  Future<void> _stopAutoplay() async {
    setState(() => _autoplayRunning = false);
    await AudioScope.of(context).stop();
  }

  Future<void> _toggleAutoplay(bool value) async {
    if (_settings == null) return;
    await _save(_settings!.copyWith(autoplay: value));
  }

  Future<void> _startAutoplay() async {
    if (_settings == null || !_settings!.autoplay || !_mediaAvailable) return;
    setState(() => _autoplayRunning = true);

    final repository = VocabularyRepository();
    final entries = <VocabularyEntry>[];
    for (final topicId in _settings!.enabledTopics) {
      entries.addAll(await repository.forTopic(topicId));
      if (entries.length >= 3) break;
    }

    if (!mounted) return;
    final audio = AudioScope.of(context);
    for (final entry in entries.take(3)) {
      if (!mounted || !_autoplayRunning) break;
      final played = await audio.playAsset(entry.audioReference);
      if (!played) break;

      await for (final status in audio.statusStream) {
        if (!mounted || !_autoplayRunning) break;
        if (status == AudioPlaybackStatus.stopped ||
            status == AudioPlaybackStatus.error) {
          break;
        }
      }
    }
    if (mounted) setState(() => _autoplayRunning = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Khu vực cha mẹ'),
        actions: [
          IconButton(
            tooltip: 'Thoát',
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: SafeArea(
        child: _error != null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(_error!, textAlign: TextAlign.center),
                ),
              )
            : _settings == null
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        Text(
                          'Cài đặt',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 12),
                        SwitchListTile(
                          value: _settings!.autoplay,
                          onChanged: _mediaAvailable
                              ? (value) => _toggleAutoplay(value)
                              : null,
                          title: const Text('Tự phát theo dãy'),
                          subtitle: Text(
                            _mediaAvailable
                                ? 'Tắt mặc định. Tự phát có thể dừng bằng nút Dừng.'
                                : 'Chưa bật: chưa có âm thanh thực.',
                          ),
                        ),
                        SwitchListTile(
                          value: _settings!.childLock,
                          onChanged: (value) async {
                            await _save(
                              _settings!.copyWith(childLock: value),
                            );
                          },
                          title: const Text('Khóa trẻ'),
                          subtitle: const Text(
                            'Đây là cài đặt ứng dụng. Trên Android, ghim ứng dụng '
                            'phải được cha mẹ bật trong phần Cài đặt thiết bị.',
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tốc độ đọc',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Slider(
                          value: _settings!.playbackSpeed,
                          min: 0.75,
                          max: 1.5,
                          divisions: 3,
                          label:
                              '${_settings!.playbackSpeed.toStringAsFixed(2)}x',
                          onChanged: (value) async {
                            final audio = AudioScope.of(context);
                            await _save(
                              _settings!.copyWith(playbackSpeed: value),
                            );
                            if (!mounted) return;
                            await audio.setSpeed(value);
                          },
                        ),
                        const Divider(),
                        Text(
                          'Chủ đề đang bật',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        for (final topic in TopicData.topics)
                          CheckboxListTile(
                            value: _settings!.enabledTopics.contains(topic.id),
                            title: Text(topic.title),
                            onChanged: (selected) async {
                              final enabled =
                                  List<String>.from(_settings!.enabledTopics);
                              if (selected == true &&
                                  !enabled.contains(topic.id)) {
                                enabled.add(topic.id);
                              } else if (selected != true) {
                                enabled.remove(topic.id);
                              }
                              await _save(
                                _settings!.copyWith(enabledTopics: enabled),
                              );
                            },
                          ),
                        const Divider(),
                        Text(
                          'Trạng thái media',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _mediaAvailable
                              ? 'Đã tìm thấy tệp âm thanh placeholder trong app.'
                              : 'Thiếu âm thanh placeholder; chưa phát được.',
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: _settings!.autoplay && _mediaAvailable
                              ? _startAutoplay
                              : null,
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Bắt đầu theo dãy'),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed:
                              _autoplayRunning ? _stopAutoplay : null,
                          icon: const Icon(Icons.stop),
                          label: const Text('Dừng tự phát'),
                        ),
                        if (_autoplayRunning) ...[
                          const SizedBox(height: 8),
                          const Text(
                            'Tự phát đang chờ mẫu âm thanh có thể phát. '
                            'Tính năng có thể dừng bất kỳ lúc nào.',
                          ),
                        ],
                        const Divider(),
                        Text(
                          'Nội dung hàng ngày',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Mẫu 25 từ theo chủ đề; chưa đặt lịch riêng.',
                        ),
                        const Divider(),
                        Text(
                          'Từ yêu thích và lịch sử',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        if (_history.isEmpty)
                          const Text('Chưa có tiến độ được lưu.')
                        else
                          for (final progress in _history.take(25))
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(
                                progress.favorite
                                    ? Icons.favorite
                                    : Icons.history,
                              ),
                              title: Text(progress.wordId),
                              subtitle: Text(
                                'Phát ${progress.playbackCount} lần'
                                '${progress.parentMarkedSpoken ? ' • Cha mẹ đánh dấu đã nói' : ''}',
                              ),
                            ),
                      ],
                    ),
                  ),
      ),
    );
  }
}
