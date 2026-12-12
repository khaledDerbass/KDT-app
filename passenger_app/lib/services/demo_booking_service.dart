import '../models/shared_trip.dart';

class DemoBookingService {
  final trips = <SharedTrip>[];
  final history = <String>[];
  DemoBookingService() {
    for (final route in [...governorateRoutes, ...universityRoutes]) {
      trips.add(
          SharedTrip(route, '${route.label}-1', 'Demo driver A', '09:00', 2));
      trips.add(
          SharedTrip(route, '${route.label}-2', 'Demo driver B', '12:00', 0));
      trips.add(
          SharedTrip(route, '${route.label}-3', 'Demo driver C', '16:00', 3));
    }
  }
  bool reserve(SharedTrip trip, int seats, bool private) {
    if (trip.closed || trip.exclusive || seats < 1 || seats > trip.available) {
      return false;
    }
    if (private && !trip.canReservePrivate) return false;
    final int? cost =
        private ? trip.route.privateFils : trip.route.seatFils * seats;
    trip.booked += private ? 4 : seats;
    trip.exclusive = private;
    history.add(
        '${trip.route.label} • ${trip.departure}\n${private ? "Private car" : "$seats shared seat(s)"} • ${cost == null ? "Price pending confirmation" : money(cost)}');
    return true;
  }

  bool depart(SharedTrip trip) {
    if (trip.closed || trip.booked == 0) return false;
    trip.closed = true;
    return true;
  }
}
