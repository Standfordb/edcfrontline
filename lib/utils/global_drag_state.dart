
import 'package:edc_frontline/models/dancer.dart';


class GlobalDragState {
  static bool isDancerBeingDragged = false;
  static String? sourceDanceId;
}

class DancerDragData {
  final Dancer dancer;
  final String? danceId; // Null if dragged from unassigned dancers

  DancerDragData({required this.dancer, this.danceId});
}

