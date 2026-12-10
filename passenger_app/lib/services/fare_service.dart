class FareService {
  static const double baseFare = 1.20;
  static const double pricePerKm = 0.280;
  static const double dayWaitingRate = 0.0376;
  static const double nightWaitingRate = 0.0479;

  static double calculateFare({
    required double distanceKm,
    double waitingMinutes = 0,
    bool isNight = false,
  }) {
    if (!distanceKm.isFinite ||
        distanceKm < 0 ||
        !waitingMinutes.isFinite ||
        waitingMinutes < 0) {
      throw ArgumentError(
          'Distance and waiting must be finite and nonnegative');
    }
    final rate = isNight ? nightWaitingRate : dayWaitingRate;
    return ((baseFare + distanceKm * pricePerKm + waitingMinutes * rate) * 1000)
            .round() /
        1000;
  }
}
