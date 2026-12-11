import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/nearest_hotel.dart';

void main() {
  group('formatDistance', () {
    test('formats distances under one kilometre in metres', () {
      expect(formatDistance(0), '0 m');
      expect(formatDistance(850.4), '850 m');
      expect(formatDistance(999), '999 m');
    });

    test('formats distances of at least one kilometre in kilometres', () {
      expect(formatDistance(1000), '1.0 km');
      expect(formatDistance(1234), '1.2 km');
    });
  });
}
