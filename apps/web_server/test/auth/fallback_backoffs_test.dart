import 'package:test/test.dart';
import 'package:web_server/src/auth/client_network.dart';
import 'package:web_server/src/auth/fallback_backoffs.dart';

// A varakozas halozatonkent (ADR 0060 D4).

void main() {
  group('FallbackBackoffs', () {
    late DateTime now;
    late FallbackBackoffs backoffs;

    setUp(() {
      now = DateTime.utc(2026, 12, 25, 21);
      backoffs = FallbackBackoffs(now: () => now);
    });

    void failOnce(String network) {
      expect(backoffs.of(network).tryBegin(), isNull);
      backoffs.of(network).end(isSuccess: false);
    }

    test('blocks one network and leaves the others alone', () {
      for (var i = 0; i < 5; i++) {
        failOnce('198.51.100.20');
      }

      expect(
        backoffs.of('198.51.100.20').remainingWait(),
        const Duration(minutes: 1),
      );
      expect(backoffs.of('192.0.2.44').remainingWait(), isNull);
    });

    test('keeps a blocked network through the sweep', () {
      for (var i = 0; i < 5; i++) {
        failOnce('198.51.100.20');
      }

      for (var i = 0; i < 5000; i++) {
        backoffs.of('net-$i');
      }

      expect(backoffs.of('198.51.100.20').remainingWait(), isNotNull);
    });
  });

  group('clientNetworkOf', () {
    test('keeps an IPv4 address as it is', () {
      expect(clientNetworkOf('198.51.100.20'), '198.51.100.20');
    });

    test('takes the addresses of one IPv6 subscriber as one', () {
      final network = clientNetworkOf('2001:db8:1:2::1');

      expect(clientNetworkOf('2001:db8:1:2:ffff:abcd:1:9'), network);
      expect(clientNetworkOf('2001:db8:1:3::1'), isNot(network));
    });

    test('keeps a text that is not an address', () {
      expect(clientNetworkOf('unknown'), 'unknown');
    });
  });
}
