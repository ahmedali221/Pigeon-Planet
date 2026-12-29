import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/core/services/referral_link_service.dart';

void main() {
  tearDown(ReferralLinkService.consume);

  group('codeFromUri', () {
    test('reads the code from the shared invite link', () {
      final uri = Uri.parse(
        'https://api.pigeon-planet.com/referrals/8f3b5488400c',
      );
      expect(ReferralLinkService.codeFromUri(uri), '8f3b5488400c');
    });

    test('reads the code from the bare route Flutter passes to go_router', () {
      expect(
        ReferralLinkService.codeFromUri(Uri.parse('/referrals/ABC999')),
        'ABC999',
      );
    });

    test('ignores other paths and malformed codes', () {
      expect(ReferralLinkService.codeFromUri(Uri.parse('/home')), isNull);
      expect(ReferralLinkService.codeFromUri(Uri.parse('/referrals')), isNull);
      expect(ReferralLinkService.codeFromUri(Uri.parse('/referrals/ab')), isNull);
      expect(
        ReferralLinkService.codeFromUri(Uri.parse('/referrals/a%20b%3Cc')),
        isNull,
      );
    });
  });

  test('capture keeps the code until it is consumed once', () {
    ReferralLinkService.capture('8f3b5488400c');
    expect(ReferralLinkService.pending.value, '8f3b5488400c');
    expect(ReferralLinkService.consume(), '8f3b5488400c');
    expect(ReferralLinkService.consume(), isNull);
  });

  test('capture rejects an invalid code', () {
    ReferralLinkService.capture('not valid!');
    expect(ReferralLinkService.pending.value, isNull);
  });
}
