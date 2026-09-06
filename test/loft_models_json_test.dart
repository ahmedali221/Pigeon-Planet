import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/features/insights/model/loft_overview_insights_model.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_bird_model.dart';
import 'package:pigeon_planet/features/transfers/model/loft_addition_request_model.dart';

void main() {
  group('PedigreeBirdModel.fromJson', () {
    test('parses the backend field names', () {
      final bird = PedigreeBirdModel.fromJson({
        'id': 7,
        'owner': 3,
        'public_id': 'pub-7',
        'ring_number': 'EG-2026-7',
        'normalized_ring_number': 'EG2026 7',
        'ring_code': 'EG',
        'ring_colour': 'blue',
        'name': 'Champion',
        'photo': 'https://cdn/photo.png',
        'description': 'fast flyer',
        'notes': 'note',
        'record_date': '2026-01-01',
        'birthday': '2024-05-01',
        'sex': 'male',
        'colour': 'red',
        'life_status': 'alive',
        'ownership_status': 'owned',
        'activity_status': 'active',
        'status': 'stock',
        'sale_price': null,
        'approximate_price': '500.00',
        'buyer_name': '',
        'buyer_phone': '',
        'point_name': '',
        'external_owner_name': 'Ali',
        'father': 10,
        'mother': 11,
        'ancestor_tree': null,
        'created': '2026-01-01T10:00:00Z',
        'modified': '2026-01-02T10:00:00Z',
      });

      expect(bird.id, 7);
      expect(bird.ringNumber, 'EG-2026-7');
      expect(bird.ringCode, 'EG');
      expect(bird.name, 'Champion');
      expect(bird.sex, 'male');
      expect(bird.status, 'stock');
      expect(bird.approximatePrice, '500.00');
      expect(bird.externalOwnerName, 'Ali');
      expect(bird.father, 10);
      expect(bird.mother, 11);
      expect(bird.created, DateTime.parse('2026-01-01T10:00:00Z'));
    });

    test('falls back to safe defaults when optional fields are missing', () {
      final bird = PedigreeBirdModel.fromJson({'id': 1, 'ring_number': 'X'});

      expect(bird.name, '');
      expect(bird.sex, 'unknown');
      expect(bird.colour, 'unknown');
      expect(bird.lifeStatus, 'alive');
      expect(bird.ownershipStatus, 'owned');
      expect(bird.father, isNull);
      expect(bird.ancestorTree, isNull);
    });

    test('toWriteJson omits sale/buyer/point fields unless the status requires them', () {
      final soldBird = PedigreeBirdModel.fromJson({
        'id': 1,
        'ring_number': 'X',
        'status': 'sold',
        'sale_price': '100',
        'buyer_name': 'Sam',
        'buyer_phone': '0100',
      });
      final json = soldBird.toWriteJson();
      expect(json['sale_price'], '100');
      expect(json['buyer_name'], 'Sam');
      expect(json['buyer_phone'], '0100');

      final stockBird = soldBird.copyWith(status: 'stock');
      final stockJson = stockBird.toWriteJson();
      expect(stockJson['sale_price'], isNull);
      expect(stockJson['buyer_name'], '');
      expect(stockJson['buyer_phone'], '');
    });
  });

  group('LoftAdditionRequestModel.fromJson', () {
    test('parses nested bird/requester/owner and status', () {
      final request = LoftAdditionRequestModel.fromJson({
        'id': 5,
        'bird': {
          'id': 1,
          'public_id': 'pub-1',
          'ring_number': 'EG-1',
          'name': 'Bird',
          'gender': 'male',
          'colour': 'blue',
          'thumbnail_url': 'https://cdn/thumb.png',
        },
        'requester': {'id': 20, 'type': 'customer', 'display_name': 'Requester'},
        'owner': {'id': 30, 'type': 'seller', 'display_name': 'Owner'},
        'status': 'approved',
        'owner_note': 'ok',
        'created': '2026-02-01T00:00:00Z',
        'decided_at': '2026-02-02T00:00:00Z',
      });

      expect(request.id, 5);
      expect(request.bird.ringNumber, 'EG-1');
      expect(request.requester.displayName, 'Requester');
      expect(request.owner.displayName, 'Owner');
      expect(request.status, LoftAdditionRequestStatus.approved);
      expect(request.isPending, isFalse);
      expect(request.decidedAt, DateTime.parse('2026-02-02T00:00:00Z'));
    });

    test('unknown status strings default to pending, mirroring the backend default', () {
      final request = LoftAdditionRequestModel.fromJson({
        'id': 5,
        'bird': {
          'id': 1,
          'ring_number': 'EG-1',
          'name': 'Bird',
          'gender': 'male',
          'colour': 'blue',
        },
        'requester': {'id': 20, 'type': 'customer', 'display_name': 'Requester'},
        'owner': {'id': 30, 'type': 'seller', 'display_name': 'Owner'},
        'status': 'something_unexpected',
        'created': '2026-02-01T00:00:00Z',
      });

      expect(request.status, LoftAdditionRequestStatus.pending);
      expect(request.isPending, isTrue);
      expect(request.decidedAt, isNull);
    });
  });

  group('LoftOverviewInsightsModel.fromJson', () {
    test('parses the backend subscriber/bird count field names', () {
      final overview = LoftOverviewInsightsModel.fromJson({
        'active_subscribed_customers_count': 42,
        'subscribed_customers_birds_count': 999,
      });

      expect(overview.subscribersCount, 42);
      expect(overview.totalBirdsCount, 999);
    });

    test('defaults missing counts to zero rather than throwing', () {
      final overview = LoftOverviewInsightsModel.fromJson(const {});

      expect(overview.subscribersCount, 0);
      expect(overview.totalBirdsCount, 0);
    });
  });
}
