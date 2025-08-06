import 'package:flutter/foundation.dart'; // Import for ChangeNotifier
import 'package:edc_frontline/models/dancer.dart';

class GlobalDragState extends ChangeNotifier {
  bool _isDancerBeingDragged = false;
  String? _sourceDanceId;

  bool get isDancerBeingDragged => _isDancerBeingDragged;
  set isDancerBeingDragged(bool value) {
    if (_isDancerBeingDragged != value) {
      _isDancerBeingDragged = value;
      notifyListeners();
    }
  }

  String? get sourceDanceId => _sourceDanceId;
  set sourceDanceId(String? value) {
    if (_sourceDanceId != value) {
      _sourceDanceId = value;
      notifyListeners();
    }
  }
}

class DancerDragData {
  final Dancer dancer;
  final String? danceId; // Null if dragged from unassigned dancers

  DancerDragData({required this.dancer, this.danceId});
}