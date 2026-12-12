import '../widgets/kdt_logo.dart';
import 'package:material_ui/material_ui.dart';
import '../core/constants.dart';
import '../models/shared_trip.dart';
import '../services/demo_booking_service.dart';
import 'internal_ride_screen.dart';
import 'shared_rides_screen.dart';

class HomeScreen extends StatefulWidget {
  final String name, phone;
  final Future<void> Function() onLogout;
  const HomeScreen(
      {super.key,
      required this.name,
      required this.phone,
      required this.onLogout});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final service = DemoBookingService();
  void open(Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  void history() => open(Scaffold(
      drawer: const KdtDrawer(),
      appBar: AppBar(title: brandTitle(const LText('Shared ride history'))),
      body: service.history.isEmpty
          ? const Center(child: LText('No demo bookings yet'))
          : ListView(children: [
              for (final item in service.history.reversed)
                ListTile(leading: const Icon(Icons.history), title: LText(item))
            ])));
  Widget tile(IconData icon, String title, String subtitle, VoidCallback tap) =>
      Card(
          child: ListTile(
              contentPadding: const EdgeInsets.all(20),
              leading: CircleAvatar(
                  radius: 28,
                  backgroundColor: burgundy,
                  foregroundColor: Colors.white,
                  child: Icon(icon)),
              title: LText(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 20)),
              subtitle: LText(subtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: tap));
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(
          backgroundColor: burgundy,
          foregroundColor: Colors.white,
          title: const KdtLogo(color: Colors.white),
          actions: [
            IconButton(onPressed: history, icon: const Icon(Icons.history))
          ]),
      drawer: Drawer(
          child: ListView(children: [
        const LanguageItems(),
        UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: burgundy),
            accountName: LText(widget.name),
            accountEmail: LText(widget.phone)),
        ListTile(
            title: const LText('Shared ride history'),
            onTap: () {
              Navigator.pop(context);
              history();
            }),
        ListTile(
            title: const LText('Sign out'),
            onTap: () {
              Navigator.pop(context);
              widget.onLogout();
            })
      ])),
      body: Center(
          child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: ListView(padding: const EdgeInsets.all(20), children: [
                LText('Welcome, ${widget.name}',
                    style: Theme.of(context).textTheme.headlineMedium),
                const LText('Choose your transportation service'),
                const SizedBox(height: 20),
                tile(
                    Icons.local_taxi,
                    'Internal Ride',
                    'مشاوير داخل المحافظة • Local private rides',
                    () => open(InternalRideScreen(
                        name: widget.name,
                        phone: widget.phone,
                        onLogout: widget.onLogout))),
                tile(
                    Icons.groups,
                    'Governorates',
                    'بين المحافظات • Shared seats or private car',
                    () => open(SharedRidesScreen(
                        title: 'Governorates',
                        routes: governorateRoutes,
                        service: service))),
                tile(
                    Icons.school,
                    'University Rides',
                    'مشاوير الجامعات • JUST transportation',
                    () => open(SharedRidesScreen(
                        title: 'University Rides',
                        routes: universityRoutes,
                        service: service))),
                const SizedBox(height: 20),
                LText('Other services',
                    style: Theme.of(context).textTheme.titleLarge),
                tile(Icons.card_giftcard, 'Gift delivery', 'Coming soon',
                    () => open(const DeliveryScreen(title: 'Gift delivery'))),
                tile(Icons.inventory_2, 'Parcel delivery', 'Coming soon',
                    () => open(const DeliveryScreen(title: 'Parcel delivery'))),
                const SizedBox(height: 12),
                const LText('Demo mode • No real reservations or payments',
                    textAlign: TextAlign.center),
              ]))));
}

class DeliveryScreen extends StatelessWidget {
  final String title;
  const DeliveryScreen({super.key, required this.title});
  @override
  Widget build(BuildContext context) => Scaffold(
      drawer: const KdtDrawer(),
      appBar: AppBar(title: brandTitle(LText(title))),
      body: const Center(
          child: Padding(
              padding: EdgeInsets.all(24),
              child: LText(
                  'Coming soon. Delivery pricing and dispatch are not configured.'))));
}
