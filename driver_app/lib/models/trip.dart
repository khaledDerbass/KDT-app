class RideRoute {
  final String from, to;
  final int seatFils;
  final int? privateFils;
  const RideRoute(this.from, this.to, this.seatFils, [this.privateFils]);
  String get label => '$from → $to';
}

const routes = [
  RideRoute('Irbid', 'Amman', 4000, 13000),
  RideRoute('Amman', 'Irbid', 4000),
  RideRoute('Zarqa', 'Amman', 2500),
  RideRoute('Amman', 'Zarqa', 2500),
  RideRoute('JUST', 'Irbid', 1750),
  RideRoute('JUST', 'Amman', 4000),
  RideRoute('JUST', 'Zarqa', 3000)
];
String money(int fils) => '${(fils / 1000).toStringAsFixed(2)} JOD';

enum TripStatus { open, closed, driving, completed, cancelled }

class Reservation {
  final String name;
  final int seats;
  final bool privateCar;
  Reservation(this.name, this.seats, this.privateCar);
}

class Trip {
  final RideRoute route;
  final DateTime departure;
  final List<Reservation> _reservations = [];
  TripStatus status = TripStatus.open;
  Trip(this.route, this.departure);
  List<Reservation> get reservations => List.unmodifiable(_reservations);
  bool get exclusive => _reservations.any((r) => r.privateCar);
  int get booked => _reservations.fold(0, (int n, r) => n + r.seats);
  int get available => status == TripStatus.open && !exclusive ? 4 - booked : 0;
  int get revenue => exclusive ? route.privateFils! : booked * route.seatFils;
  void reserve(String name, int seats, {bool privateCar = false}) {
    if (name.trim().isEmpty ||
        status != TripStatus.open ||
        exclusive ||
        seats < 1 ||
        seats > available ||
        (privateCar && (booked != 0 || route.privateFils == null))) {
      throw StateError('Reservation unavailable');
    }
    _reservations.add(Reservation(name.trim(), seats, privateCar));
  }

  void remove(Reservation r) {
    if (status == TripStatus.open) _reservations.remove(r);
  }

  void close() {
    if (status == TripStatus.open) status = TripStatus.closed;
  }

  void start() {
    if ((status == TripStatus.open || status == TripStatus.closed) &&
        booked > 0) {
      status = TripStatus.driving;
    }
  }

  void complete() {
    if (status == TripStatus.driving) status = TripStatus.completed;
  }

  void cancel() {
    if ((status == TripStatus.open || status == TripStatus.closed) &&
        booked == 0) {
      status = TripStatus.cancelled;
    }
  }
}
