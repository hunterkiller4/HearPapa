import 'package:flutter/widgets.dart';
import 'package:giong_ba_ke/services/audio_service.dart';

class AudioScope extends InheritedWidget {
  const AudioScope({
    required this.service,
    required super.child,
    super.key,
  });

  final AudioService service;

  static AudioService of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AudioScope>();
    assert(scope != null, 'AudioScope is not above this widget.');
    return scope!.service;
  }

  @override
  bool updateShouldNotify(AudioScope oldWidget) =>
      oldWidget.service != service;
}
