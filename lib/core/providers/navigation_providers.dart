import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Index of the active bottom-navigation tab (0=Home, 1=Search,
/// 2=Favorites, 3=Profile). Screens can switch tabs programmatically,
/// e.g. the Favorites empty-state → 'Browse services'.
final bottomNavIndexProvider = StateProvider.autoDispose<int>((ref) => 0);
