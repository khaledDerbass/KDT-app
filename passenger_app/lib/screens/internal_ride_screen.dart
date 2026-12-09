import 'package:material_ui/material_ui.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import '../core/constants.dart';
import '../services/location_service.dart';
import 'welcome_screen.dart';
import '../services/address_service.dart';
import '../services/routing_service.dart';

class InternalRideScreen extends StatefulWidget {
  final String name, phone;
  const InternalRideScreen({super.key, required this.name, required this.phone});
  @override
  State<InternalRideScreen> createState() => _InternalRideScreenState();
}
class _InternalRideScreenState extends State<InternalRideScreen> {
  final destination = TextEditingController();
  final rides = <String>[];
  final locationService = LocationService();
  MapLibreMapController? mapController;
  LatLng? pickup;
  AddressResult? dropoff;
  bool searching = false;
  bool quoting = false;
  Line? routeLine;
  final addressService = AddressService();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) locate(); });
  }
  Future<void> searchDestination() async {
    final query = destination.text.trim();
    if (query.length < 2 || searching) return;
    setState(() => searching = true);
    try {
      final results = await addressService.search(query);
      if (!mounted) return;
      final selected = await showModalBottomSheet<AddressResult>(context: context,
        builder: (ctx) => SafeArea(child: ListView(shrinkWrap: true, children: [
          const ListTile(title: Text('Select your destination')),
          if (results.isEmpty) const ListTile(title: Text('No addresses found. Try another search.')),
          for (final result in results) ListTile(leading: const Icon(Icons.place), title: Text(result.label), onTap: () => Navigator.pop(ctx, result)),
        ])));
      if (!mounted || selected == null) return;
      setState(() { dropoff = selected; destination.text = selected.label; });
      await mapController?.animateCamera(CameraUpdate.newLatLngZoom(selected.point, 15));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Address search or map unavailable. Please retry.')));
    } finally { if (mounted) setState(() => searching = false); }
  }

  bool locating = false;
  String? locationError;

  Future<void> locate() async {
    if (!mounted || locating) return;
    setState(() { locating = true; locationError = null; });
    try {
      final position = await locationService.currentPosition();
      if (!mounted) return;
      final point = LatLng(position.latitude, position.longitude);
      setState(() => pickup = point);
      await centerPickup();
    } catch (error) {
      if (mounted) {
        setState(() => locationError = error is StateError
          ? error.message.toString() : 'Could not get location. Check permissions and retry.');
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
      if (mounted) setState(() => locationError = 'Location found, but map centering failed.');
    }
  }

  @override
  void dispose() { destination.dispose(); super.dispose(); }
  Future<void> book() async {
    if (dropoff == null) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Search and select a destination first'))); return; }
    if (pickup == null) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Select a pickup location first'))); return; }
    if (quoting) return;
    final start = pickup!;
    final end = dropoff!;
    setState(() => quoting = true);
    try {
      final quote = await RoutingService().quote(start, end.point);
      if (!mounted || pickup != start || dropoff != end) return;
      final controller = mapController;
      if (controller != null) {
        try {
          if (routeLine != null) await controller.removeLine(routeLine!);
          routeLine = await controller.addLine(LineOptions(geometry: quote.points, lineColor: '#800020', lineWidth: 5));
        } catch (_) { /* Quote remains usable if map drawing fails. */ }
      }
      if (!mounted || pickup != start || dropoff != end) return;
      final price = quote.fare.toStringAsFixed(2);
      final confirmed = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
        title: const Text('Estimated ride'),
        content: Text('${end.label}\n\nDistance: ${quote.km.toStringAsFixed(1)} km\nDriving time: ${quote.minutes.ceil()} min\nEstimated fare: $price JOD\n\nDemo tariff: 1 JOD + 0.35 JOD/km. No real driver or payment.'),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save demo ride'))],
      ));
      if (mounted && confirmed == true) setState(() => rides.add('${end.label} • $price JOD'));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Driving route unavailable. Please retry.')));
    } finally {
      if (mounted) setState(() => quoting = false);
    }
  }

  void openHistory() { Navigator.push(context, MaterialPageRoute(builder: (_) => Scaffold(appBar: AppBar(title: const Text('Ride history')), body: rides.isEmpty ? const Center(child: Text('No demo rides yet')) : ListView(children: [for (final ride in rides.reversed) ListTile(leading: const Icon(Icons.history), title: Text(ride), subtitle: const Text('Demo ride'))])))); }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(backgroundColor: burgundy, foregroundColor: Colors.white, title: const Text('Internal Ride'), actions: [IconButton(onPressed: openHistory, icon: const Icon(Icons.history), tooltip: 'Ride history')]),
    drawer: Drawer(child: SafeArea(child: ListView(children: [UserAccountsDrawerHeader(decoration: const BoxDecoration(color: burgundy), accountName: Text(widget.name), accountEmail: Text(widget.phone), currentAccountPicture: const CircleAvatar(child: Icon(Icons.person))), ListTile(leading: const Icon(Icons.history), title: const Text('Ride history'), onTap: () { Navigator.pop(context); openHistory(); }), ListTile(leading: const Icon(Icons.logout), title: const Text('Sign out'), onTap: () => Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const WelcomeScreen()), (_) => false))]))),
    body: Stack(children: [
      Positioned.fill(child: MapLibreMap(styleString: mapStyleUrl,
        onMapCreated: (controller) { mapController = controller; },
        onStyleLoadedCallback: () { if (pickup == null) { locate(); } else { centerPickup(); } },
        onMapClick: (_, point) { if (!locating) setState(() { pickup = point; locationError = null; }); },
        initialCameraPosition: const CameraPosition(target: LatLng(31.9539,35.9106), zoom: 11.5))),
      Positioned(top: 16, left: 16, right: 16, child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: Card(child: Padding(padding: const EdgeInsets.all(12), child: TextField(controller: destination, onChanged: (_) => setState(() => dropoff = null), onSubmitted: (_) => searchDestination(), decoration: InputDecoration(hintText: 'Where are you going?', prefixIcon: const Icon(Icons.search), suffixIcon: IconButton(onPressed: searching ? null : searchDestination, icon: searching ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.arrow_forward)), border: InputBorder.none))))))),
      Positioned(bottom: 16, left: 16, right: 16, child: SafeArea(top: false, child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [Expanded(child: Text(pickup == null ? 'Pickup not selected' : 'Pickup: ${pickup!.latitude.toStringAsFixed(5)}, ${pickup!.longitude.toStringAsFixed(5)}')), IconButton(onPressed: locating ? null : locate, tooltip: 'Use my current location', icon: locating ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.my_location, color: burgundy))]),
        const Text('Tap the map to choose a pickup manually.'),
        if (dropoff != null) Text('Destination: ${dropoff!.label}', maxLines: 2, overflow: TextOverflow.ellipsis),
        if (locationError != null) Text(locationError!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        const SizedBox(height: 8),
        Text('Book a ride', style: Theme.of(context).textTheme.headlineSmall), const SizedBox(height: 12),
        const SizedBox(height: 12), FilledButton.icon(onPressed: quoting ? null : book, icon: const Icon(Icons.local_taxi), label: Text(quoting ? 'Calculating route...' : 'Choose a ride')), const SizedBox(height: 6), const Text('Demo mode', textAlign: TextAlign.center),
      ]))))))),
    ]),
  );
}
