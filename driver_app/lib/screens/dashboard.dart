import 'package:material_ui/material_ui.dart';
import '../models/trip.dart';
import '../widgets/kdt_logo.dart';

class Dashboard extends StatefulWidget {
  final Future<void> Function()? onLogout;
  final String accountName;

  const Dashboard({
    super.key,
    this.onLogout,
    this.accountName = '',
  });

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  final trips = <Trip>[];
  bool online = false;
  int tab = 0;
  String date(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  Future<void> createTrip() async {
    RideRoute route = routes.first;
    DateTime departure = DateTime.now().add(const Duration(hours: 1));
    final result = await showDialog<Trip>(
        context: context,
        builder: (ctx) => StatefulBuilder(
            builder: (ctx, update) => AlertDialog(
                    title: const LText('Create trip'),
                    content: SingleChildScrollView(
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                      DropdownButton<RideRoute>(
                          isExpanded: true,
                          value: route,
                          items: routes
                              .map((r) => DropdownMenuItem(
                                  value: r, child: LText(r.label)))
                              .toList(),
                          onChanged: (r) {
                            if (r != null) update(() => route = r);
                          }),
                      LText('Shared: ${money(route.seatFils)} / seat'),
                      LText(
                          'Private: ${route.privateFils == null ? "Not configured" : money(route.privateFils!)}'),
                      ListTile(
                          title: LText(date(departure)),
                          trailing: const Icon(Icons.calendar_month),
                          onTap: () async {
                            final now = DateTime.now();
                            final day = await showDatePicker(
                                context: ctx,
                                initialDate: departure,
                                firstDate:
                                    DateTime(now.year, now.month, now.day),
                                lastDate: now.add(const Duration(days: 365)));
                            if (day == null || !ctx.mounted) return;
                            final time = await showTimePicker(
                                context: ctx,
                                initialTime: TimeOfDay.fromDateTime(departure));
                            if (time != null && ctx.mounted) {
                              update(() => departure = DateTime(day.year,
                                  day.month, day.day, time.hour, time.minute));
                            }
                          }),
                    ])),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const LText('Cancel')),
                      FilledButton(
                          onPressed: departure.isAfter(DateTime.now())
                              ? () => Navigator.pop(ctx, Trip(route, departure))
                              : null,
                          child: const LText('Publish demo trip'))
                    ])));
    if (result != null && mounted) setState(() => trips.add(result));
  }

  Future<void> reserve(Trip trip) async {
    final name = TextEditingController();
    int seats = 1;
    bool privateCar = false;
    await showDialog<void>(
        context: context,
        builder: (ctx) => StatefulBuilder(
            builder: (ctx, update) => AlertDialog(
                    title: const LText('Simulate passenger booking'),
                    content: SingleChildScrollView(
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                      TextField(
                          controller: name,
                          decoration: InputDecoration(
                              labelText: tr(context, "Passenger name")),
                          onChanged: (_) => update(() {})),
                      SwitchListTile(
                          title: const LText('Entire car'),
                          value: privateCar,
                          onChanged:
                              trip.booked == 0 && trip.route.privateFils != null
                                  ? (v) => update(() => privateCar = v)
                                  : null),
                      DropdownButton<int>(
                          value: seats,
                          items: List.generate(
                              trip.available,
                              (i) => DropdownMenuItem(
                                  value: i + 1,
                                  child: LText('${i + 1} passenger(s)'))),
                          onChanged: (v) {
                            if (v != null) update(() => seats = v);
                          }),
                      LText(money(privateCar
                          ? trip.route.privateFils!
                          : seats * trip.route.seatFils)),
                    ])),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const LText('Cancel')),
                      FilledButton(
                          onPressed: name.text.trim().isEmpty
                              ? null
                              : () {
                                  setState(() => trip.reserve(name.text, seats,
                                      privateCar: privateCar));
                                  Navigator.pop(ctx);
                                },
                          child: const LText('Confirm demo booking'))
                    ])));
    name.dispose();
  }

  Widget tripCard(Trip t) => Card(
      child: Padding(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            LText(t.route.label, style: Theme.of(context).textTheme.titleLarge),
            LText('${date(t.departure)} • ${t.status.name}'),
            const SizedBox(height: 12),
            Row(
                children: List.generate(
                    4,
                    (i) => Expanded(
                        child: Padding(
                            padding: const EdgeInsets.all(3),
                            child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                    color: i < t.booked || t.exclusive
                                        ? const Color(0xFF800020)
                                        : Colors.grey.shade200,
                                    borderRadius: BorderRadius.circular(8)),
                                child: Icon(Icons.event_seat,
                                    color: i < t.booked || t.exclusive
                                        ? Colors.white
                                        : Colors.black54)))))),
            LText(
                '${t.booked}/4 passengers • ${t.available} bookable seats${t.exclusive ? " • Private car" : ""}'),
            LText('Gross fare: ${money(t.revenue)}'),
            for (final r in t.reservations)
              ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: LText(r.name),
                  subtitle: LText(
                      '${r.seats} passenger(s)${r.privateCar ? " • Private" : ""}'),
                  trailing: t.status == TripStatus.open
                      ? IconButton(
                          tooltip: tr(context, "Remove demo reservation"),
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(() => t.remove(r)))
                      : null),
            Wrap(spacing: 8, runSpacing: 8, children: [
              if (t.available > 0)
                OutlinedButton(
                    onPressed: () => reserve(t),
                    child: const LText('Demo booking')),
              if (t.status == TripStatus.open)
                OutlinedButton(
                    onPressed: () => setState(t.close),
                    child: const LText('Close bookings')),
              if ((t.status == TripStatus.open ||
                      t.status == TripStatus.closed) &&
                  t.booked > 0)
                FilledButton(
                    onPressed: () => setState(t.start),
                    child: const LText('Start trip')),
              if (t.status == TripStatus.driving)
                FilledButton(
                    onPressed: () => setState(t.complete),
                    child: const LText('Complete trip')),
              if ((t.status == TripStatus.open ||
                      t.status == TripStatus.closed) &&
                  t.booked == 0)
                TextButton(
                    onPressed: () => setState(t.cancel),
                    child: const LText('Cancel trip')),
            ])
          ])));
  @override
  Widget build(BuildContext context) {
    final completed =
        trips.where((t) => t.status == TripStatus.completed).toList();
    final active = trips
        .where((t) =>
            t.status != TripStatus.completed &&
            t.status != TripStatus.cancelled)
        .toList();
    final total = completed.fold(0, (int n, t) => n + t.revenue);
    return Scaffold(
        drawer: const KdtDrawer(),
        appBar: AppBar(
          title: brandTitle(LText(['Home', 'History', 'Earnings'][tab])),
          centerTitle: true,
          actions: [
            if (widget.onLogout != null)
              IconButton(
                tooltip: 'Sign out',
                onPressed: () => widget.onLogout!(),
                icon: const Icon(Icons.logout),
              ),
          ],
        ),
        body: Center(
            child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView(padding: const EdgeInsets.all(16), children: [
                  const LText('DEMO MODE • Local data only'),
                  if (tab == 0) ...[
                    SwitchListTile(
                        title: LText(online ? 'Online (demo)' : 'Offline'),
                        subtitle:
                            const LText('Availability is not broadcast yet'),
                        value: online,
                        onChanged: (v) => setState(() => online = v)),
                    Card(
                        child: ListTile(
                            title: const LText('Completed trip gross fares'),
                            subtitle: LText('${completed.length} trips'),
                            trailing: LText(money(total)))),
                    FilledButton.icon(
                        onPressed: online ? createTrip : null,
                        icon: const Icon(Icons.add),
                        label: const LText('Create shared / private trip')),
                    const SizedBox(height: 16),
                    LText('Active trips',
                        style: Theme.of(context).textTheme.titleLarge),
                    if (active.isEmpty) const LText('No active trips'),
                    ...active.map(tripCard),
                    const Card(
                        child: ListTile(
                            leading: Icon(Icons.local_taxi),
                            title: LText('Internal ride requests'),
                            subtitle: LText(
                                'Requires passenger backend connection'))),
                    const Card(
                        child: ListTile(
                            leading: Icon(Icons.local_shipping),
                            title: LText('Gift and parcel requests'),
                            subtitle: LText('Coming later'))),
                  ] else if (tab == 1) ...[
                    LText('Trip history',
                        style: Theme.of(context).textTheme.titleLarge),
                    ...trips
                        .where((t) =>
                            t.status == TripStatus.completed ||
                            t.status == TripStatus.cancelled)
                        .map(tripCard),
                    if (trips.every((t) =>
                        t.status != TripStatus.completed &&
                        t.status != TripStatus.cancelled))
                      const LText('No past trips')
                  ] else ...[
                    LText('Gross completed fares: ${money(total)}',
                        style: Theme.of(context).textTheme.headlineSmall),
                    const LText(
                        'Demo totals before commission, expenses or payouts.'),
                    for (final t in completed)
                      ListTile(
                          title: LText(t.route.label),
                          trailing: LText(money(t.revenue)))
                  ],
                ]))),
        bottomNavigationBar: NavigationBar(
            selectedIndex: tab,
            onDestinationSelected: (v) => setState(() => tab = v),
            destinations: [
              NavigationDestination(
                  icon: const Icon(Icons.home), label: tr(context, "Home")),
              NavigationDestination(
                  icon: const Icon(Icons.history),
                  label: tr(context, "History")),
              NavigationDestination(
                  icon: const Icon(Icons.wallet),
                  label: tr(context, "Earnings"))
            ]));
  }
}
