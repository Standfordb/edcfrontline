## ToDo List

### Optimize DanceCard Rebuilding

**Problem:** The `DanceCard` rebuilds unnecessarily when drag-and-drop operations occur, impacting performance. The current `GlobalDragState` with static variables doesn't allow for granular UI updates.

**Solution:** Implement `GlobalDragState` as a `ChangeNotifier` and use the `provider` package for targeted widget rebuilds.

**Steps:**

1.  **Convert `GlobalDragState` to a `ChangeNotifier`:**
    *   Open `lib/utils/global_drag_state.dart`.
    *   Change `class GlobalDragState { ... }` to `class GlobalDragState extends ChangeNotifier { ... }`.
    *   Modify `isDancerBeingDragged` and `sourceDanceId` to be private (`_isDancerBeingDragged`, `_sourceDanceId`) with public getters and setters.
    *   In the setters for `_isDancerBeingDragged` and `_sourceDanceId`, call `notifyListeners()` after updating the value.

    ```dart
    // lib/utils/global_drag_state.dart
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
    ```

2.  **Provide `GlobalDragState` to the Widget Tree:**
    *   Open `lib/main.dart`.
    *   Add `provider` to `pubspec.yaml` if not already present: `provider: ^6.0.0` (or latest version).
    *   Import `package:provider/provider.dart`.
    *   Wrap the `MaterialApp` (or the root of your dashboard screen) with `ChangeNotifierProvider`.

    ```dart
    // lib/main.dart (example)
    import 'package:flutter/material.dart';
    import 'package:provider/provider.dart';
    import 'package:edc_frontline/utils/global_drag_state.dart';
    import 'package:edc_frontline/screens/splash_screen.dart'; // Assuming this is your initial screen

    void main() {
      runApp(
        ChangeNotifierProvider(
          create: (context) => GlobalDragState(),
          child: const MyApp(),
        ),
      );
    }

    class MyApp extends StatelessWidget {
      const MyApp({super.key});

      @override
      Widget build(BuildContext context) {
        return MaterialApp(
          title: 'ES FrontLine',
          theme: ThemeData(
            primarySwatch: Colors.blue,
            visualDensity: VisualDensity.adaptivePlatformDensity,
          ),
          home: const SplashScreen(),
        );
      }
    }
    ```

3.  **Use `Consumer` or `Selector` for Targeted Rebuilds:**
    *   **In `lib/widgets/dance_card.dart`:**
        *   Locate the `Draggable` widget.
        *   Modify `onDragStarted` and `onDragEnd` to use `Provider.of<GlobalDragState>(context, listen: false)`.

        ```dart
        // lib/widgets/dance_card.dart (inside Draggable)
        // ...
        onDragStarted: () {
          Provider.of<GlobalDragState>(context, listen: false).isDancerBeingDragged = true;
          Provider.of<GlobalDragState>(context, listen: false).sourceDanceId = dance.id;
        },
        onDragEnd: (details) {
          Provider.of<GlobalDragState>(context, listen: false).isDancerBeingDragged = false;
          Provider.of<GlobalDragState>(context, listen: false).sourceDanceId = null;
        },
        // ...
        ```
    *   **In `lib/widgets/dance_drag_target_area.dart`:**
        *   Locate the `DragTarget` widget.
        *   Modify `onWillAcceptWithDetails` and `onAcceptWithDetails` to use `Provider.of<GlobalDragState>(context, listen: false)`.
        *   Update `_startCollapseTimer` to use `Provider.of<GlobalDragState>(context, listen: true)` or `context.watch<GlobalDragState>()` if it needs to react to changes, or `context.read<GlobalDragState>()` if it only needs to read the current value. For the timer, `listen: false` is likely appropriate as the timer itself doesn't need to rebuild, just read the value.

        ```dart
        // lib/widgets/dance_drag_target_area.dart (inside _DanceDragTargetAreaState)
        // ...
        void _startCollapseTimer() {
          _expandTimer?.cancel();
          if (_collapseTimer == null || !_collapseTimer!.isActive) {
            _collapseTimer = Timer(const Duration(seconds: 2), () {
              // Use listen: false as the timer doesn't need to rebuild when state changes
              if (widget.isExpanded && Provider.of<GlobalDragState>(context, listen: false).isDancerBeingDragged) {
                widget.onCollapse();
              }
            });
          }
        }
        // ...
        // Inside DragTarget's onWillAcceptWithDetails and onAcceptWithDetails
        // ...
        // Access GlobalDragState like this:
        final globalDragState = Provider.of<GlobalDragState>(context, listen: false);
        // Then use globalDragState.sourceDanceId, globalDragState.isDancerBeingDragged
        // ...
        ```

4.  **Remove direct static access to `GlobalDragState`:**
    *   Go through `lib/screens/dashboard_screen.dart` and `lib/widgets/dancer_section.dart` and replace any direct static calls to `GlobalDragState.isDancerBeingDragged` with `Provider.of<GlobalDragState>(context, listen: false).isDancerBeingDragged` or `context.read<GlobalDragState>().isDancerBeingDragged`.

This approach will ensure that only the necessary widgets rebuild when the drag state changes, leading to better performance.
