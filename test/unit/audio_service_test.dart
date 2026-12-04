import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:giong_ba_ke/services/audio_service.dart';

void main() {
  test('audio never auto-resumes after an interruption', () {
    expect(AudioLifecyclePolicy.shouldResumeAfterInterruption, isFalse);
  });

  test('background lifecycle states stop playback', () {
    expect(
      AudioLifecyclePolicy.shouldStopForLifecycleChange(
        AppLifecycleState.inactive,
      ),
      isTrue,
    );
    expect(
      AudioLifecyclePolicy.shouldStopForLifecycleChange(
        AppLifecycleState.hidden,
      ),
      isTrue,
    );
    expect(
      AudioLifecyclePolicy.shouldStopForLifecycleChange(
        AppLifecycleState.paused,
      ),
      isTrue,
    );
  });

  test('resumed lifecycle state does not force playback to restart', () {
    expect(
      AudioLifecyclePolicy.shouldStopForLifecycleChange(
        AppLifecycleState.resumed,
      ),
      isFalse,
    );
  });
}
