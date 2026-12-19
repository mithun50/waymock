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
}
