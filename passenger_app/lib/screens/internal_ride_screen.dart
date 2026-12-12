import '../widgets/kdt_logo.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import '../core/constants.dart';
import '../services/location_service.dart';
import 'trip_meter_screen.dart';
import '../services/address_service.dart';
import '../services/routing_service.dart';

class InternalRideScreen extends StatefulWidget {
  final String name, phone;
  final Future<void> Function() onLogout;
  const InternalRideScreen(
      {super.key,
      required this.name,
      required this.phone,
      required this.onLogout});
  @override
  State<InternalRideScreen> createState() => _InternalRideScreenState();
}

class _InternalRideScreenState extends State<InternalRideScreen> {
  final destination = TextEditingController();
  final rides = <String>[];
  final locationService = LocationService();
  MapLibreMapController? mapController;
  LatLng? pickup;
  String? pickupLabel;
  bool resolvingPickup = false, resolvingDestination = false;
  int pickupLookup = 0, destinationLookup = 0;

  Future<void> resolvePickup() async {
    final point = pickup;
    if (point == null) return;
    final token = ++pickupLookup;
    setState(() {
      pickupLabel = null;
      resolvingPickup = true;
    });
    try {
      final label = await addressService.reverse(point);
      if (mounted && token == pickupLookup) setState(() => pickupLabel = label);
    } catch (_) {
      // Keep exact coordinates usable when the address provider is unavailable.
    } finally {
      if (mounted && token == pickupLookup) {
        setState(() => resolvingPickup = false);
      }
    }
  }

  Future<void> resolveDestination() async {
    final selected = dropoff;
    if (selected == null) return;
    final token = ++destinationLookup;
    setState(() => resolvingDestination = true);
    try {
      final label = await addressService.reverse(selected.point);
      if (mounted &&
          token == destinationLookup &&
          identical(dropoff, selected)) {
        setState(() {
          dropoff = AddressResult(label, selected.point);
          destination.text = label;
        });
      }
    } catch (_) {
      // The selected point remains valid even without a readable address.
    } finally {
      if (mounted && token == destinationLookup) {
        setState(() => resolvingDestination = false);
      }
    }
  }

  AddressResult? dropoff;
  bool searching = false;
  bool quoting = false;
  Line? routeLine;
  Circle? pickupMarker, destinationMarker;
  RouteQuote? currentQuote;
  bool styleReady = false;
  bool selectingPickup = true;
  int revision = 0;
  String? routeError;
  Future<void> mapQueue = Future.value();

  Future<void> refreshRoute() async {
    final token = ++revision;
    final start = pickup;
    final end = dropoff?.point;
    setState(() {
      currentQuote = null;
      routeError = null;
      quoting = start != null && end != null;
    });
    await drawRoute(token, null);
    if (!mounted || token != revision || start == null || end == null) return;
    try {
      final result = await RoutingService().quote(start, end);
      if (!mounted || token != revision) return;
      setState(() {
        currentQuote = result;
        quoting = false;
      });
      await drawRoute(token, result);
    } catch (_) {
      if (mounted && token == revision) {
        setState(() {
          quoting = false;
          routeError = 'Driving route unavailable. Retry.';
        });
      }
    }
  }

  Future<void> drawRoute(int token, RouteQuote? quote) {
    mapQueue = mapQueue.then((_) async {
      final c = mapController;
      if (!mounted || token != revision || !styleReady || c == null) return;
      try {
        if (routeLine != null) {
          await c.removeLine(routeLine!);
          routeLine = null;
        }
        if (pickupMarker != null) {
          await c.removeCircle(pickupMarker!);
          pickupMarker = null;
        }
        if (destinationMarker != null) {
          await c.removeCircle(destinationMarker!);
          destinationMarker = null;
        }
        if (pickup != null) {
          pickupMarker = await c.addCircle(CircleOptions(
              geometry: pickup!,
              circleRadius: 9,
              circleColor: '#268B51',
              circleStrokeColor: '#FFFFFF',
              circleStrokeWidth: 3));
        }
        if (dropoff != null) {
          destinationMarker = await c.addCircle(CircleOptions(
              geometry: dropoff!.point,
              circleRadius: 9,
              circleColor: '#800020',
              circleStrokeColor: '#FFFFFF',
              circleStrokeWidth: 3));
        }
        if (quote != null && quote.points.isNotEmpty && token == revision) {
          routeLine = await c.addLine(LineOptions(
              geometry: quote.points, lineColor: '#800020', lineWidth: 5));
          final points = [
            ...quote.points,
            if (pickup != null) pickup!,
            if (dropoff != null) dropoff!.point
          ];
          double south = points.first.latitude,
              north = south,
              west = points.first.longitude,
              east = west;
          for (final p in points) {
            if (p.latitude < south) south = p.latitude;
            if (p.latitude > north) north = p.latitude;
            if (p.longitude < west) west = p.longitude;
            if (p.longitude > east) east = p.longitude;
          }
          await c.animateCamera(CameraUpdate.newLatLngBounds(
              LatLngBounds(
                  southwest: LatLng(south - .0001, west - .0001),
                  northeast: LatLng(north + .0001, east + .0001)),
              left: 35,
              right: 35,
              top: 35,
              bottom: 35));
        }
      } catch (_) {
        if (mounted && token == revision) {
          setState(() => routeError = 'Map drawing failed. Retry.');
        }
      }
    });
    return mapQueue;
  }

  final addressService = AddressService();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) locate();
    });
  }

  Future<void> searchDestination() async {
    final query = destination.text.trim();
    if (query.length < 2 || searching) return;
    setState(() => searching = true);
    try {
      final results = await addressService.search(query);
      if (!mounted) return;
      final selected = await showModalBottomSheet<AddressResult>(
          context: context,
          builder: (ctx) => SafeArea(
                  child: ListView(shrinkWrap: true, children: [
                const ListTile(title: LText('Select your destination')),
                if (results.isEmpty)
                  const ListTile(
                      title: LText('No addresses found. Try another search.')),
                for (final result in results)
                  ListTile(
                      leading: const Icon(Icons.place),
                      title: LText(result.label),
                      onTap: () => Navigator.pop(ctx, result)),
              ])));
      if (!mounted || selected == null) return;
      setState(() {
        destinationLookup++;
        resolvingDestination = false;
        dropoff = selected;
        destination.text = selected.label;
      });
      await refreshRoute();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content:
                LText('Address search or map unavailable. Please retry.')));
      }
    } finally {
      if (mounted) setState(() => searching = false);
    }
  }

  bool locating = false;
  String? locationError;

  Future<void> locate() async {
    if (!mounted || locating) return;
    setState(() {
      locating = true;
      locationError = null;
    });
    try {
      final position = await locationService.currentPosition();
      if (!mounted) return;
      final point = LatLng(position.latitude, position.longitude);
      setState(() => pickup = point);
      resolvePickup();
      if (dropoff == null) await centerPickup();
      await refreshRoute();
    } catch (error) {
      if (mounted) {
        setState(() => locationError = error is StateError
            ? error.message.toString()
            : 'Could not get location. Check permissions and retry.');
      }
    } finally {
      if (mounted) setState(() => locating = false);
    }
  }

  Future<void> centerPickup() async {
    final point = pickup;
    final controller = mapController;
    if (!mounted || point == null || controller == null) return;
    try {
      await controller.animateCamera(CameraUpdate.newLatLngZoom(point, 16));
    } catch (_) {
      if (mounted) {
        setState(
            () => locationError = 'Location found, but map centering failed.');
      }
    }
  }

  @override
  void dispose() {
    destination.dispose();
    super.dispose();
  }

  Future<void> book() async {
    if (dropoff == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: LText('Search and select a destination first')));
      return;
    }
    if (pickup == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: LText('Select a pickup location first')));
      return;
    }
    final quote = currentQuote;
    if (quoting || quote == null) return;
    final end = dropoff!;
    final price = quote.fare.toStringAsFixed(3);
    final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
              title: const LText('Confirm demo ride'),
              content: LText(
                  '${end.label} • $price JOD (estimate, excludes waiting)'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const LText('Cancel')),
                FilledButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const LText('Open demo trip meter'))
              ],
            ));
    if (!mounted || confirmed != true) return;
    final finalFare = await Navigator.push<double>(
        context,
        MaterialPageRoute(
          builder: (_) =>
              TripMeterScreen(routeKm: quote.km, destination: end.label),
        ));
    if (mounted && finalFare != null) {
      setState(() =>
          rides.add('${end.label} • ${finalFare.toStringAsFixed(3)} JOD'));
    }
  }

  void openHistory() {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => Scaffold(
                drawer: const KdtDrawer(),
                appBar: AppBar(title: brandTitle(const LText('Ride history'))),
                body: rides.isEmpty
                    ? const Center(child: LText('No demo rides yet'))
                    : ListView(children: [
                        for (final ride in rides.reversed)
                          ListTile(
                              leading: const Icon(Icons.history),
                              title: LText(ride),
                              subtitle: const LText('Demo ride'))
                      ]))));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            backgroundColor: burgundy,
            foregroundColor: Colors.white,
            title: brandTitle(const LText('Internal Ride')),
            actions: [
              IconButton(
                  onPressed: openHistory,
                  icon: const Icon(Icons.history),
                  tooltip: tr(context, "Ride history"))
            ]),
        drawer: Drawer(
            child: SafeArea(
                child: ListView(children: [
          const LanguageItems(),
          UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: burgundy),
              accountName: LText(widget.name),
              accountEmail: LText(widget.phone),
              currentAccountPicture:
                  const CircleAvatar(child: Icon(Icons.person))),
          ListTile(
              leading: const Icon(Icons.history),
              title: const LText('Ride history'),
              onTap: () {
                Navigator.pop(context);
                openHistory();
              }),
          ListTile(
              leading: const Icon(Icons.logout),
              title: const LText('Sign out'),
              onTap: () {
                final logout = widget.onLogout;
                final navigator = Navigator.of(context);
                navigator.pop();
                navigator.popUntil((route) => route.isFirst);
                logout();
              })
        ]))),
        body: Column(children: [
          Expanded(
              child: MapLibreMap(
                  styleString: mapStyleUrl,
                  onMapCreated: (controller) {
                    mapController = controller;
                  },
                  onStyleLoadedCallback: () {
                    styleReady = true;
                    routeLine = null;
                    pickupMarker = null;
                    destinationMarker = null;
                    if (pickup == null) {
                      locate();
                    } else if (dropoff == null) {
                      centerPickup();
                    }
                    refreshRoute();
                  },
                  onMapClick: (_, point) {
                    if (locating) return;
                    setState(() {
                      if (selectingPickup) {
                        pickup = point;
                        locationError = null;
                      } else {
                        dropoff = AddressResult('Selected map location', point);
                        destination.text = dropoff!.label;
                      }
                    });
                    if (selectingPickup) {
                      resolvePickup();
                    } else {
                      resolveDestination();
                    }
                    refreshRoute();
                  },
                  initialCameraPosition: const CameraPosition(
                      target: LatLng(31.9539, 35.9106), zoom: 11.5))),
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Center(
                  child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Card(
                          child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: TextField(
                                  controller: destination,
                                  onChanged: (_) {
                                    setState(() {
                                      destinationLookup++;
                                      resolvingDestination = false;
                                      dropoff = null;
                                    });
                                    refreshRoute();
                                  },
                                  onSubmitted: (_) => searchDestination(),
                                  decoration: InputDecoration(
                                      hintText:
                                          tr(context, "Where are you going?"),
                                      prefixIcon: const Icon(Icons.search),
                                      suffixIcon: IconButton(
                                          onPressed: searching
                                              ? null
                                              : searchDestination,
                                          icon: searching
                                              ? const SizedBox(
                                                  width: 20,
                                                  height: 20,
                                                  child:
                                                      CircularProgressIndicator(
                                                          strokeWidth: 2))
                                              : const Icon(
                                                  Icons.arrow_forward)),
                                      border: InputBorder.none))))))),
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: SafeArea(
                  top: false,
                  child: Center(
                      child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: Card(
                              child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Row(children: [
                                          Expanded(
                                              child: LText(pickup == null
                                                  ? 'Pickup not selected'
                                                  : (resolvingPickup
                                                      ? 'Finding pickup address...'
                                                      : pickupLabel ??
                                                          'Pickup: ${pickup!.latitude.toStringAsFixed(5)}, ${pickup!.longitude.toStringAsFixed(5)}'))),
                                          IconButton(
                                              onPressed:
                                                  locating ? null : locate,
                                              tooltip: tr(context,
                                                  "Use my current location"),
                                              icon: locating
                                                  ? const SizedBox(
                                                      width: 20,
                                                      height: 20,
                                                      child:
                                                          CircularProgressIndicator(
                                                              strokeWidth: 2))
                                                  : const Icon(
                                                      Icons.my_location,
                                                      color: burgundy))
                                        ]),
                                        if (pickup != null &&
                                            pickupLabel == null &&
                                            !resolvingPickup)
                                          TextButton(
                                              onPressed: resolvePickup,
                                              child: const LText(
                                                  'Retry pickup address')),
                                        Wrap(children: [
                                          ChoiceChip(
                                              label: const LText(
                                                  'Set pickup on map'),
                                              selected: selectingPickup,
                                              onSelected: (_) => setState(() =>
                                                  selectingPickup = true)),
                                          ChoiceChip(
                                              label: const LText(
                                                  'Set destination on map'),
                                              selected: !selectingPickup,
                                              onSelected: (_) => setState(() =>
                                                  selectingPickup = false))
                                        ]),
                                        if (dropoff != null)
                                          LText(
                                              'Destination: ${dropoff!.label}',
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis),
                                        if (dropoff != null &&
                                            dropoff!.label ==
                                                'Selected map location')
                                          TextButton(
                                              onPressed: resolvingDestination
                                                  ? null
                                                  : resolveDestination,
                                              child: LText(resolvingDestination
                                                  ? 'Finding destination address...'
                                                  : 'Find destination address')),
                                        if (locationError != null)
                                          LText(locationError!,
                                              style: TextStyle(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .error)),
                                        const SizedBox(height: 8),
                                        if (currentQuote != null)
                                          LText(
                                              '${currentQuote!.km.toStringAsFixed(1)} km • ${currentQuote!.minutes.ceil()} min • ${currentQuote!.fare.toStringAsFixed(3)} JOD (estimate, excludes waiting)'),
                                        if (routeError != null)
                                          TextButton(
                                              onPressed: refreshRoute,
                                              child: LText(routeError!)),
                                        const SizedBox(height: 12),
                                        FilledButton.icon(
                                            onPressed:
                                                quoting || currentQuote == null
                                                    ? null
                                                    : book,
                                            icon: const Icon(Icons.local_taxi),
                                            label: LText(quoting
                                                ? 'Calculating route...'
                                                : 'Choose a ride')),
                                        const SizedBox(height: 6),
                                        const LText('Demo mode',
                                            textAlign: TextAlign.center),
                                      ]))))))),
        ]),
      );
}
