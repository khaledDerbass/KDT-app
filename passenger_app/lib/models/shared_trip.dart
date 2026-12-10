class RideRoute {
  final String from, to;
  final int seatFils;
  final int? privateFils;
  const RideRoute(this.from, this.to, this.seatFils, [this.privateFils]);
  String get label => '$from → $to';
}

const governorateRoutes = [
  RideRoute('Irbid', 'Amman', 4000, 13000),
  RideRoute('Amman', 'Irbid', 4000),
  RideRoute('Zarqa', 'Amman', 2500),
  RideRoute('Amman', 'Zarqa', 2500)
];
const universityRoutes = [
  RideRoute('JUST', 'Irbid', 1750),
  RideRoute('JUST', 'Amman', 4000),
  RideRoute('JUST', 'Zarqa', 3000)
];
String money(int fils) => '${(fils / 1000).toStringAsFixed(2)} JOD';

class SharedTrip {
  final RideRoute route;
  final String id, driver, departure;
  int booked;
  bool closed = false, exclusive = false;
  SharedTrip(this.route, this.id, this.driver, this.departure, this.booked);
  int get available => closed || exclusive ? 0 : 4 - booked;
  bool get canReservePrivate => booked == 0 && available == 4;
}
