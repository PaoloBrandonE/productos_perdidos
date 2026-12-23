import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campus_lost_found/config/firebase_config.dart';

void main() {
  test(
    'Android and web have different app IDs but share the real database',
    () {
      final native = FirebaseConfig.optionsFor(
        isWeb: false,
        platform: TargetPlatform.android,
      );
      final web = FirebaseConfig.optionsFor(
        isWeb: true,
        platform: TargetPlatform.android,
      );
      expect(native.appId, '1:423841914292:android:4c82dbcc2151d33a83a6e1');
      expect(web.appId, '1:423841914292:web:bb55a08852a52d8483a6e1');
      expect(native.projectId, web.projectId);
      expect(native.apiKey, isEmpty);
      expect(web.apiKey, isEmpty);
      expect(
        FirebaseConfig.configuredFor(
          isWeb: false,
          platform: TargetPlatform.android,
        ),
        isFalse,
      );
      expect(FirebaseConfig.requireConfiguration, throwsStateError);
    },
  );
  test('Unsupported native platforms fail explicitly', () {
    expect(
      () =>
          FirebaseConfig.optionsFor(isWeb: false, platform: TargetPlatform.iOS),
      throwsUnsupportedError,
    );
  });
}
