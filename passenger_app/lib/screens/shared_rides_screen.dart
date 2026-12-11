import '../widgets/kdt_logo.dart';
import 'package:material_ui/material_ui.dart';
import '../core/constants.dart';
import '../models/shared_trip.dart';
import '../services/demo_booking_service.dart';
import '../services/governorate_service.dart';

class SharedRidesScreen extends StatefulWidget {
  final String title;
  final List<RideRoute> routes;
  final DemoBookingService service;
  const SharedRidesScreen(
      {super.key,
      required this.title,
      required this.routes,
      required this.service});
  @override
  State<SharedRidesScreen> createState() => _SharedRidesScreenState();
}

class _SharedRidesScreenState extends State<SharedRidesScreen> {
  String? origin;
  String? destination;
  bool locating = false;
  String? locationError;
  bool get university => widget.routes.every((r) => r.from == 'JUST');
  @override
  void initState() {
    super.initState();
    if (university) {
      origin = 'JUST';
    } else {
      detectOrigin();
    }
  }

  Future<void> detectOrigin() async {
    setState(() {
      locating = true;
      locationError = null;
      origin = null;
      destination = null;
    });
    try {
      final detected = await GovernorateService().detect();
      if (!mounted) return;
      setState(() {
        origin = detected;
        locating = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        locating = false;
        locationError =
            'Unable to detect your governorate. Allow location access and retry.';
      });
    }
  }

  bool availableOnly = true;
  bool privateOnly = false;
  @override
  Widget build(BuildContext context) {
    final from = origin;
    final destinations = widget.routes
        .where((r) => r.from == from)
        .map((r) => r.to)
        .toSet()
        .toList();
    final matches = widget.routes
        .where((r) => r.from == from && r.to == destination)
        .toList();
    final selected = matches.isEmpty ? null : matches.first;
    final trips = widget.service.trips
        .where((t) =>
            t.route == selected &&
            (!availableOnly || t.available > 0) &&
            (!privateOnly || t.canReservePrivate))
        .toList();
    return Scaffold(
        drawer: const KdtDrawer(),
        appBar: AppBar(
            title: brandTitle(LText(widget.title)),
            backgroundColor: burgundy,
            foregroundColor: Colors.white),
        body: Center(
            child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: ListView(padding: const EdgeInsets.all(20), children: [
                  LText('Plan your journey',
                      style: Theme.of(context).textTheme.headlineSmall),
                  const LText(
                      'Fixed fares per passenger. Only configured routes are shown.'),
                  const SizedBox(height: 16),
                  if (locating) const LinearProgressIndicator(),
                  Card(
                      child: ListTile(
                          leading: Icon(
                              university ? Icons.school : Icons.my_location,
                              color: burgundy),
                          title: LText(from ??
                              (locating
                                  ? 'Detecting location...'
                                  : 'Location unavailable')),
                          subtitle: LText(university
                              ? 'Departure campus'
                              : 'Current governorate • automatic GPS'),
                          trailing: university
                              ? null
                              : IconButton(
                                  onPressed: locating ? null : detectOrigin,
                                  icon: const Icon(Icons.refresh)))),
                  if (locationError != null) LText(locationError!),
                  const SizedBox(height: 16),
                  if (from != null && destinations.isEmpty)
                    const LText(
                        'No configured routes from your governorate yet.'),
                  if (destinations.isNotEmpty)
                    LText('Where would you like to go?',
                        style: Theme.of(context).textTheme.titleLarge),
                  for (final route
                      in widget.routes.where((r) => r.from == from))
                    Card(
                        child: ListTile(
                            selected: destination == route.to,
                            leading:
                                const Icon(Icons.location_on, color: burgundy),
                            title: LText(route.to),
                            subtitle: LText(
                                'From $from • ${money(route.seatFils)} per seat'),
                            trailing: Icon(
                                destination == route.to
                                    ? Icons.check_circle
                                    : Icons.chevron_right,
                                color: burgundy),
                            onTap: () =>
                                setState(() => destination = route.to))),
                  if (selected != null)
                    Card(
                        child: ListTile(
                            leading: const Icon(Icons.route, color: burgundy),
                            title: LText(selected.label),
                            subtitle: LText(
                                '${money(selected.seatFils)} per seat • ${selected.privateFils == null ? "Private: price pending confirmation" : "Private: ${money(selected.privateFils!)}"}'))),
                  SwitchListTile(
                      title: const LText('Available trips only'),
                      value: availableOnly,
                      onChanged: (v) => setState(() => availableOnly = v)),
                  SwitchListTile(
                      title: LText(
                          '${KdtBrandLanguage.of(context).value == 'ar' ? 'كدت' : 'KDT'} Private — entire car'),
                      subtitle: const LText(
                          'Shared seats are unavailable in private mode'),
                      value: privateOnly,
                      onChanged: privateOnly
                          ? null
                          : (v) => setState(() => privateOnly = v)),
                  if (privateOnly)
                    TextButton(
                        onPressed: () => setState(() => privateOnly = false),
                        child: const LText(
                            'Cancel private selection and start again')),
                  const LText(
                      'Example drivers and departure times — demo only'),
                  if (selected == null)
                    const Padding(
                        padding: EdgeInsets.all(16),
                        child: LText('Choose a destination to see trips.')),
                  if (selected != null && trips.isEmpty)
                    const Padding(
                        padding: EdgeInsets.all(16),
                        child: LText(
                            'No matching trips. Try changing your filters.')),
                  for (final trip in trips)
                    Card(
                        child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  LText('${trip.driver} • ${trip.departure}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge),
                                  LText('${money(trip.route.seatFils)} / seat'),
                                  LText(trip.closed
                                      ? 'Departed'
                                      : trip.exclusive
                                          ? 'Private reservation'
                                          : '${trip.booked}/4 reserved • ${trip.available} available'),
                                  Row(children: [
                                    for (int i = 0; i < 4; i++)
                                      Padding(
                                          padding: const EdgeInsets.all(4),
                                          child: Icon(Icons.event_seat,
                                              color: i < trip.booked
                                                  ? burgundy
                                                  : Colors.green))
                                  ]),
                                  FilledButton(
                                      onPressed: trip.available == 0
                                          ? null
                                          : () async {
                                              await Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                      builder: (_) =>
                                                          SeatBookingScreen(
                                                              trip: trip,
                                                              service: widget
                                                                  .service,
                                                              initialPrivate:
                                                                  privateOnly,
                                                              onPrivateSelected:
                                                                  () {
                                                                if (mounted) {
                                                                  setState(() =>
                                                                      privateOnly =
                                                                          true);
                                                                }
                                                              })));
                                              if (mounted) setState(() {});
                                            },
                                      child:
                                          const LText('View booking options')),
                                ]))),
                ]))));
  }
}

class SeatBookingScreen extends StatefulWidget {
  final SharedTrip trip;
  final DemoBookingService service;
  final bool initialPrivate;
  final VoidCallback? onPrivateSelected;
  const SeatBookingScreen(
      {super.key,
      required this.trip,
      required this.service,
      this.initialPrivate = false,
      this.onPrivateSelected});
  @override
  State<SeatBookingScreen> createState() => _SeatBookingScreenState();
}

class _SeatBookingScreenState extends State<SeatBookingScreen> {
  late bool private;
  @override
  void initState() {
    super.initState();
    private = widget.initialPrivate;
  }

  int seats = 1;
  @override
  Widget build(BuildContext context) {
    final trip = widget.trip;
    final canPrivate = trip.canReservePrivate;
    final int? total =
        private ? trip.route.privateFils : trip.route.seatFils * seats;
    return Scaffold(
        drawer: const KdtDrawer(),
        appBar: AppBar(title: brandTitle(LText(trip.route.label))),
        body: Center(
            child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: ListView(padding: const EdgeInsets.all(20), children: [
                  LText(
                      '${trip.booked}/4 reserved • ${trip.available} available',
                      style: Theme.of(context).textTheme.titleLarge),
                  Card(
                      child: ListTile(
                          enabled: !private && trip.available > 0,
                          leading: Icon(
                              private
                                  ? Icons.circle_outlined
                                  : Icons.check_circle,
                              color: burgundy),
                          title: LText(
                              '${KdtBrandLanguage.of(context).value == 'ar' ? 'كدت' : 'KDT'} Shared'),
                          subtitle: LText(
                              '${money(trip.route.seatFils)} per passenger'),
                          onTap: private || trip.available == 0
                              ? null
                              : () => setState(() => private = false))),
                  Card(
                      child: ListTile(
                          enabled: canPrivate,
                          leading: Icon(
                              private
                                  ? Icons.check_circle
                                  : Icons.circle_outlined,
                              color: burgundy),
                          title: LText(
                              '${KdtBrandLanguage.of(context).value == 'ar' ? 'كدت' : 'KDT'} Private'),
                          subtitle: LText(!canPrivate
                              ? 'Unavailable — car not fully available'
                              : trip.route.privateFils == null
                                  ? 'Entire car • Price pending confirmation'
                                  : '${money(trip.route.privateFils!)} for entire car'),
                          onTap: canPrivate && !private
                              ? () {
                                  setState(() => private = true);
                                  widget.onPrivateSelected?.call();
                                }
                              : null)),
                  if (!private && trip.available > 0)
                    DropdownButtonFormField<int>(
                        initialValue: seats,
                        decoration: InputDecoration(
                            labelText: tr(context, "Seats needed")),
                        items: [
                          for (int i = 1; i <= trip.available; i++)
                            DropdownMenuItem(value: i, child: LText('$i'))
                        ],
                        onChanged: (v) => setState(() => seats = v ?? 1)),
                  const SizedBox(height: 16),
                  Wrap(spacing: 12, runSpacing: 12, children: [
                    for (int i = 0; i < 4; i++)
                      Chip(
                          avatar: Icon(Icons.event_seat,
                              color: i < trip.booked
                                  ? burgundy
                                  : private || i < trip.booked + seats
                                      ? Colors.blue
                                      : Colors.green),
                          label: LText(i < trip.booked
                              ? 'Reserved'
                              : private || i < trip.booked + seats
                                  ? 'Selected'
                                  : 'Available'))
                  ]),
                  const SizedBox(height: 16),
                  LText(
                      total == null
                          ? 'Total: Price pending confirmation'
                          : 'Total: ${money(total)}',
                      style: Theme.of(context).textTheme.headlineSmall),
                  LText(private
                      ? 'Entire vehicle reserved exclusively for you.'
                      : 'Shared fares do not increase if the driver departs with empty seats.'),
                  const SizedBox(height: 16),
                  FilledButton(
                      onPressed: (trip.available == 0 ||
                              (private && !canPrivate))
                          ? null
                          : () {
                              if (widget.service.reserve(
                                  trip, private ? 1 : seats, private)) {
                                Navigator.pop(context);
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: LText('Booking unavailable')));
                              }
                            },
                      child: LText(private
                          ? 'Reserve entire car (demo)'
                          : 'Reserve seats (demo)')),
                  const LText(
                      'Demo only — bookings reset when you reload or sign out.'),
                ]))));
  }
}
