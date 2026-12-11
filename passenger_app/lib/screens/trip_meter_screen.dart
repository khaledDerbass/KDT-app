import '../widgets/kdt_logo.dart';
import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../services/fare_service.dart';

// Local simulation: no driver connection or real distance measurement.
class TripMeterScreen extends StatefulWidget {
  final double routeKm;
  final String destination;
  const TripMeterScreen(
      {super.key, required this.routeKm, required this.destination});
  @override
  State<TripMeterScreen> createState() => _TripMeterScreenState();
}

class _TripMeterScreenState extends State<TripMeterScreen> {
  final waiting = Stopwatch();
  final journey = Stopwatch();
  Timer? ticker;
  bool night = false;
  bool started = false;
  double km = 0;
  double get fare => FareService.calculateFare(
      distanceKm: km,
      waitingMinutes: waiting.elapsedMilliseconds / 60000,
      isNight: night);
  String clock(Stopwatch watch) {
    final seconds = watch.elapsed.inSeconds;
    return '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    ticker?.cancel();
    waiting.stop();
    journey.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        drawer: const KdtDrawer(),
        appBar: AppBar(title: brandTitle(const LText('Demo trip meter'))),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          LText(widget.destination,
              style: Theme.of(context).textTheme.titleLarge),
          const LText(
              'Simulation only: distance and waiting are controlled manually. No real charges.'),
          SwitchListTile(
              title: const LText('Night waiting rate'),
              value: night,
              onChanged: started ? null : (v) => setState(() => night = v)),
          LText('${fare.toStringAsFixed(3)} JOD',
              style: Theme.of(context).textTheme.headlineMedium),
          LText('Elapsed trip: ${clock(journey)}'),
          LText('Chargeable waiting: ${clock(waiting)}'),
          LText(
              'Simulated distance: ${km.toStringAsFixed(2)} / ${widget.routeKm.toStringAsFixed(2)} km'),
          if (!started)
            FilledButton(
                onPressed: () => setState(() {
                      started = true;
                      journey.start();
                    }),
                child: const LText('Start demo trip')),
          if (started) ...[
            if (widget.routeKm > 0)
              Slider(
                  min: 0,
                  max: widget.routeKm,
                  value: km,
                  onChanged: waiting.isRunning
                      ? null
                      : (v) {
                          if (v >= km) setState(() => km = v);
                        }),
            OutlinedButton(
                onPressed: () => setState(() {
                      if (waiting.isRunning) {
                        waiting.stop();
                      } else {
                        waiting.start();
                      }
                    }),
                child: LText(waiting.isRunning
                    ? 'Stop waiting'
                    : 'Start chargeable waiting')),
            FilledButton(
                onPressed: () {
                  waiting.stop();
                  journey.stop();
                  Navigator.pop(context, fare);
                },
                child: const LText('Complete demo trip')),
          ],
        ]),
      );
}
