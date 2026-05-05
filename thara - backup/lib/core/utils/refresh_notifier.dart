import 'package:flutter/foundation.dart';

/// A simple global notifier to broadcast data updates (like new farmers or animals)
/// to ensure screens in different tabs refresh their state.
class GlobalRefreshNotifier extends ChangeNotifier {
  static final GlobalRefreshNotifier _instance = GlobalRefreshNotifier._internal();
  factory GlobalRefreshNotifier() => _instance;
  GlobalRefreshNotifier._internal();

  /// Notify listeners that animal data has changed
  void notifyAnimalUpdate() {
    notifyListeners();
  }

  /// Notify listeners that farmer data has changed
  void notifyFarmerUpdate() {
    notifyListeners();
  }
}


