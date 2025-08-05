// import 'package:flutter_test/flutter_test.dart';
// import 'package:teska_piper_tts/teska_piper_tts.dart';
// import 'package:teska_piper_tts/teska_piper_tts_platform_interface.dart';
// import 'package:teska_piper_tts/teska_piper_tts_method_channel.dart';
// import 'package:plugin_platform_interface/plugin_platform_interface.dart';

// class MockTeskaPiperTtsPlatform
//     with MockPlatformInterfaceMixin
//     implements TeskaPiperTtsPlatform {
//   @override
//   Future<String?> getPlatformVersion() => Future.value('42');
// }

// void main() {
//   final TeskaPiperTtsPlatform initialPlatform = TeskaPiperTtsPlatform.instance;

//   test('$MethodChannelTeskaPiperTts is the default instance', () {
//     expect(initialPlatform, isInstanceOf<MethodChannelTeskaPiperTts>());
//   });

//   test('getPlatformVersion', () async {
//     TeskaPiperTts teskaPiperTtsPlugin = TeskaPiperTts.instance;
//     MockTeskaPiperTtsPlatform fakePlatform = MockTeskaPiperTtsPlatform();
//     TeskaPiperTtsPlatform.instance = fakePlatform;

//     expect(await teskaPiperTtsPlugin.getPlatformVersion(), '42');
//   });
// }
