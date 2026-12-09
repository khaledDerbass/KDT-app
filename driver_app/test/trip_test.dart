import 'package:flutter_test/flutter_test.dart';
import 'package:kdt_driver/models/trip.dart';

void main() {
  test('shared fare stays fixed and capacity is enforced', () {
    final t = Trip(routes.first, DateTime(2030));
    t.reserve('A', 1);
    expect(t.revenue, 4000);
    expect(t.available, 3);
    expect(() => t.reserve('B', 4), throwsStateError);
    expect(() => t.reserve('B', 1, privateCar: true), throwsStateError);
    t.start();
    expect(t.status, TripStatus.driving);
    expect(t.available, 0);
    t.complete();
    expect(t.revenue, 4000);
  });
  test('private car blocks all remaining seats', () {
    final t = Trip(routes.first, DateTime(2030));
    t.reserve('A', 1, privateCar: true);
    expect(t.revenue, 13000);
    expect(t.available, 0);
    expect(() => t.reserve('B', 1), throwsStateError);
  });
}
