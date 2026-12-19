import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:waymock/services/mock_service_client.dart';
import 'package:waymock/services/update_service.dart';

void main() {
  group('Calendar versions', () {
    test('are recognised as comparable versions', () {
      expect(UpdateService.looksLikeVersion('v2026.12.19'), isTrue);
      expect(UpdateService.looksLikeVersion('2026.12.19.1'), isTrue);
    });

    test('compare by date, then same-day release number', () {
      expect(UpdateService.isNewer('v2026.12.20', '2026.12.19'), isTrue);
      expect(UpdateService.isNewer('v2026.12.19.1', '2026.12.19'), isTrue);
      expect(UpdateService.isNewer('v2026.12.19', '2026.12.19.1'), isFalse);
      expect(UpdateService.isNewer('v2027.1.5', '2026.12.31'), isTrue);
      expect(UpdateService.isNewer('v2026.12.9', '2026.12.10'), isFalse);
      expect(UpdateService.isNewer('v2026.12.19', '2026.12.19'), isFalse);
    });
  });

  group('SetupState.buildNumberHint', () {
    String hint(String brand) =>
        SetupState(developerOptions: false, manufacturer: brand).buildNumberHint;

    test('points Samsung users at Software information', () {
      expect(hint('samsung'), contains('Software information'));
    });

    test('points Xiaomi family users at the OS version', () {
      expect(hint('Xiaomi'), contains('OS version'));
      expect(hint('POCO'), contains('OS version'));
    });

    test('falls back to Build number', () {
      expect(hint('Google'), contains('Build number'));
      expect(hint(''), contains('Build number'));
    });
  });

  group('UpdateService.parseRelease APK choice', () {
    String release(List<String> names) => jsonEncode({
          'tag_name': 'v2026.12.20',
          'name': 'Waymock 2026.12.20',
          'assets': [
            for (final n in names)
              {'name': n, 'browser_download_url': 'https://x/$n', 'size': 1},
          ],
        });
    const all = [
      'Waymock-2026.12.20-universal.apk',
      'Waymock-2026.12.20-armeabi-v7a.apk',
      'Waymock-2026.12.20-arm64-v8a.apk',
      'Waymock-2026.12.20-x86_64.apk',
    ];

    test('picks the most preferred ABI the device supports', () {
      final r = UpdateService.parseRelease(release(all),
          abis: ['arm64-v8a', 'armeabi-v7a', 'armeabi'])!;
      expect(r.apkUrl, endsWith('-arm64-v8a.apk'));
    });

    test('falls back to a lower ABI, then universal', () {
      expect(
        UpdateService.parseRelease(release(all),
                abis: ['armeabi-v7a', 'armeabi'])!
            .apkUrl,
        endsWith('-armeabi-v7a.apk'),
      );
      expect(
        UpdateService.parseRelease(release(all), abis: ['riscv64'])!.apkUrl,
        endsWith('-universal.apk'),
      );
    });

    test('still works with a single legacy APK', () {
      final r = UpdateService.parseRelease(
          release(['Waymock-2026.12.19.apk']),
          abis: ['arm64-v8a'])!;
      expect(r.apkUrl, endsWith('Waymock-2026.12.19.apk'));
    });
  });

  group('MockStatus.paused', () {
    test('defaults to not paused', () {
      expect(MockStatus.fromMap({'active': true}).paused, isFalse);
    });

    test('reads the paused flag from the service', () {
      final status = MockStatus.fromMap({'active': true, 'paused': true});
      expect(status.active, isTrue);
      expect(status.paused, isTrue);
    });
  });
}
