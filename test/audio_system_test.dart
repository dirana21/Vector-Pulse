import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_pulse/core/services/audio_system.dart';
import 'package:vector_pulse/domain/models/weapon.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('gameplay audio pause blocks weapon sounds but allows level cues', () async {
    final calls = <MethodCall>[];
    const channel = MethodChannel('vector_pulse/audio');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return null;
        });

    await AudioSystem.pauseGameplay();
    AudioSystem.playWeapon(WeaponType.pulse);
    AudioSystem.playEffect('level_up', 1);
    await Future<void>.delayed(Duration.zero);

    expect(calls.map((call) => call.method), contains('pauseGameplay'));
    expect(
      calls.where(
        (call) =>
            call.method == 'playSfx' &&
            (call.arguments as Map<Object?, Object?>)['family'] == 'pulse',
      ),
      isEmpty,
    );
    expect(
      calls.where(
        (call) =>
            call.method == 'playSfx' &&
            (call.arguments as Map<Object?, Object?>)['family'] == 'level_up',
      ),
      hasLength(1),
    );

    await AudioSystem.resumeGameplay();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });
}
