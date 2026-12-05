/// Formats a distance in km for display, e.g. 0.45 → '450 m', 3.2 → '3.2 km',
/// 12.8 → '13 km'.
String formatDistance(double km) {
  if (km < 1) return '${(km * 1000).round()} m';
  if (km < 10) return '${km.toStringAsFixed(1)} km';
  return '${km.round()} km';
}
