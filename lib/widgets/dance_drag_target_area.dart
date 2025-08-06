import 'dart:async';
import 'package:flutter/material.dart';
import 'package:edc_frontline/models/dance.dart';
import 'package:edc_frontline/models/dancer.dart';
import 'package:edc_frontline/services/dance_service.dart';
import 'package:edc_frontline/utils/global_drag_state.dart';

class DanceDragTargetArea extends StatefulWidget {
  final Dance dance;
  final Widget child;
  final bool isExpanded;
  final VoidCallback onExpand;
  final VoidCallback onCollapse;
  final DanceService danceService;

  const DanceDragTargetArea({
    super.key,
    required this.dance,
    required this.child,
    required this.isExpanded,
    required this.onExpand,
    required this.onCollapse,
    required this.danceService,
  });

  @override
  State<DanceDragTargetArea> createState() => _DanceDragTargetAreaState();
}

class _DanceDragTargetAreaState extends State<DanceDragTargetArea> {
  Timer? _expandTimer;
  Timer? _collapseTimer;

  @override
  void dispose() {
    _expandTimer?.cancel();
    _collapseTimer?.cancel();
    super.dispose();
  }

  void _startExpandTimer() {
    _collapseTimer?.cancel();
    if (_expandTimer == null || !_expandTimer!.isActive) {
      _expandTimer = Timer(const Duration(seconds: 1), () {
        if (!widget.isExpanded) {
          widget.onExpand();
        }
      });
    }
  }

  void _startCollapseTimer() {
    _expandTimer?.cancel();
    if (_collapseTimer == null || !_collapseTimer!.isActive) {
      _collapseTimer = Timer(const Duration(seconds: 1), () {
        if (widget.isExpanded && GlobalDragState.isDancerBeingDragged) {
          widget.onCollapse();
        }
      });
    }
  }

  void _cancelExpandTimer() {
    _expandTimer?.cancel();
  }

  void _cancelCollapseTimer() {
    _collapseTimer?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    return DragTarget<Object>(
      onWillAcceptWithDetails: (details) {
        _cancelCollapseTimer();
        String? dancerId;
        final data = details.data;
        if (data is Dancer) {
          dancerId = data.id;
        } else if (data is DancerDragData) {
          dancerId = data.dancer.id;
        }

        // If the dancer is being dragged from this dance card back into itself, always accept.
        if (GlobalDragState.sourceDanceId == widget.dance.id && dancerId != null && widget.dance.dancerIds.contains(dancerId)) {
          return true;
        }

        return dancerId != null && !widget.dance.dancerIds.contains(dancerId);
      },
      onMove: (_) {
        _cancelCollapseTimer(); // Cancel collapse when re-entering
        if (!widget.isExpanded) {
          _startExpandTimer();
        }
      },
      onAcceptWithDetails: (details) async { // Made async
        GlobalDragState.isDancerBeingDragged = false; // Reset global drag state on successful accept
        _cancelExpandTimer();
        String? dancerId;
        final data = details.data;
        if (data is Dancer) {
          dancerId = data.id;
        } else if (data is DancerDragData) {
          dancerId = data.dancer.id;
        }

        // If the dancer is being dragged from this dance card back into itself, do nothing.
        if (GlobalDragState.sourceDanceId == widget.dance.id && dancerId != null && widget.dance.dancerIds.contains(dancerId)) {
          return; // Do nothing, dancer is already assigned to this dance
        }

        if (dancerId != null) {
          // Add dancer to the target dance
          final updatedDancerIds = List<String>.from(widget.dance.dancerIds);
          if (!updatedDancerIds.contains(dancerId)) { // Prevent adding duplicate
            updatedDancerIds.add(dancerId);
            final updatedDance = widget.dance.copyWith(dancerIds: updatedDancerIds);
            await widget.danceService.updateDance(updatedDance); // Await the update

            // Remove dancer from the source dance if it came from another dance
            if (GlobalDragState.sourceDanceId != null && GlobalDragState.sourceDanceId != widget.dance.id) {
              final sourceDance = await widget.danceService.getDanceById(GlobalDragState.sourceDanceId!);
              if (sourceDance != null) {
                final updatedSourceDancerIds = List<String>.from(sourceDance.dancerIds);
                updatedSourceDancerIds.remove(dancerId);
                final updatedSourceDance = sourceDance.copyWith(dancerIds: updatedSourceDancerIds);
                await widget.danceService.updateDance(updatedSourceDance); // Await the update
              }
            }
          }
        }
      },
      onLeave: (details) {
        if (widget.isExpanded) {
          _startCollapseTimer();
        } else {
          _cancelExpandTimer();
        }
      },
      builder: (context, candidateData, rejectedData) {
        return widget.child;
      },
    );
  }
}
