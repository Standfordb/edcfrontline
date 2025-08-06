import 'package:flutter/material.dart';
import 'package:edc_frontline/models/dance.dart';
import 'package:edc_frontline/models/dancer.dart';
import 'package:edc_frontline/models/choreographer.dart';
import 'package:edc_frontline/utils/age_calculator.dart';
import 'package:edc_frontline/widgets/dance_card.dart';
import 'package:edc_frontline/services/choreographer_service.dart';
import 'package:edc_frontline/services/dancer_service.dart';
import 'package:edc_frontline/services/dance_service.dart';
import 'package:edc_frontline/widgets/dance_drag_target_area.dart';
import 'package:collection/collection.dart';

// Helper class defined at the top level
class _PreparedDance {
  final Dance dance;
  final int averageAge;
  final Choreographer? choreographer;
  final List<Dancer> assignedDancers;

  _PreparedDance({required this.dance, required this.averageAge, this.choreographer, required this.assignedDancers});
}

class DanceSection extends StatefulWidget {
  final List<Dance> dances;
  final List<Dancer> dancers;
  final List<Choreographer> choreographers;
  final DateTime seasonStartDate;
  final ChoreographerService choreographerService;
  final DancerService dancerService;
  final DanceService danceService;

  const DanceSection({
    super.key,
    required this.dances,
    required this.dancers,
    required this.choreographers,
    required this.seasonStartDate,
    required this.choreographerService,
    required this.dancerService,
    required this.danceService,
  });

  @override
  State<DanceSection> createState() => DanceSectionState();
}

class DanceSectionState extends State<DanceSection> {
  String? _expandedDanceId;
  final Map<String, GlobalKey> _cardKeys = {};
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();
  final List<String> _activeFilters = [];
  String _liveFilter = '';

  // State for pre-calculated ages
  List<_PreparedDance> _preparedDances = [];
  

  @override
  void initState() {
    super.initState();
    // Initial calculation
    _prepareDanceData();
  }

  @override
  void didUpdateWidget(DanceSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Recalculate if the source data changes
    if (widget.dances != oldWidget.dances || widget.dancers != oldWidget.dancers) {
      _prepareDanceData();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  // Pre-calculates ages for all dances
  Future<void> _prepareDanceData() async {
    if (!mounted) return;
    setState(() {
      // _isLoading = true; // Removed loading state
    });

    final calculatedDances = <_PreparedDance>[];
    for (final dance in widget.dances) {
      final age = await AgeCalculator.calculateAverageAgeAsOfUpcomingYear(
          dance.dancerIds, widget.dancerService);
      final choreographer = widget.choreographers.firstWhereOrNull((c) => c.id == dance.choreographerId);
      final assignedDancers = await widget.dancerService.getDancerByIds(dance.dancerIds);
      calculatedDances.add(_PreparedDance(dance: dance, averageAge: age, choreographer: choreographer, assignedDancers: assignedDancers));
    }

    if (mounted) {
      setState(() {
        _preparedDances = calculatedDances;
        // _isLoading = false; // Removed loading state
      });
    }
  }

  void _addFilter(String filter) {
    if (filter.isNotEmpty && !_activeFilters.contains(filter)) {
      setState(() {
        _activeFilters.add(filter);
        _searchController.clear();
        _liveFilter = '';
        _focusNode.requestFocus();
      });
    }
  }

  void _removeFilter(String filter) {
    setState(() {
      _activeFilters.remove(filter);
    });
  }

  void collapseExpandedDanceCard() {
    if (_expandedDanceId != null) {
      setState(() {
        _expandedDanceId = null;
      });
    }
  }

  // Synchronous getter for filtered dances
  List<_PreparedDance> get _filteredDances {
    List<_PreparedDance> dances = _preparedDances;

    // Apply active filters
    for (var filter in _activeFilters) {
      dances = dances.where((preparedDance) => _danceContains(preparedDance, filter)).toList();
    }

    // Apply live search filter
    if (_liveFilter.isNotEmpty) {
      dances = dances.where((preparedDance) => _danceContains(preparedDance, _liveFilter)).toList();
    }

    return dances;
  }

  // Synchronous filter logic
  bool _danceContains(_PreparedDance preparedDance, String query) {
    final lowerCaseQuery = query.toLowerCase().trim();
    final dance = preparedDance.dance;

    if (lowerCaseQuery.startsWith('age:')) {
      return _handleAgeQuery(preparedDance, lowerCaseQuery);
    }

    final potentialAge = int.tryParse(lowerCaseQuery);
    if (potentialAge != null && preparedDance.averageAge == potentialAge) {
      return true;
    }

    // Check dance properties
    if (dance.title.toLowerCase().contains(lowerCaseQuery) ||
        (dance.songTitle?.toLowerCase().contains(lowerCaseQuery) ?? false) ||
        (dance.style?.toLowerCase().contains(lowerCaseQuery) ?? false) ||
        (dance.category?.toDisplayString().toLowerCase().contains(lowerCaseQuery) ?? false)) {
      return true;
    }

    // Check choreographer name
    if (preparedDance.choreographer != null &&
        preparedDance.choreographer!.name.toLowerCase().contains(lowerCaseQuery)) {
      return true;
    }

    // Check dancer names
    for (var dancerId in dance.dancerIds) {
      final dancer = widget.dancers.firstWhereOrNull((d) => d.id == dancerId);
      if (dancer != null && dancer.name.toLowerCase().contains(lowerCaseQuery)) {
        return true;
      }
    }

    return false;
  }

  // Synchronous age query handler
  bool _handleAgeQuery(_PreparedDance preparedDance, String query) {
    final formula = query.substring(4).trim();
    if (formula.isEmpty) return false;

    final averageAge = preparedDance.averageAge.toDouble();

    if (formula.contains('-')) {
      final parts = formula.split('-');
      if (parts.length == 2) {
        final lower = double.tryParse(parts[0].trim());
        final upper = double.tryParse(parts[1].trim());
        if (lower != null && upper != null) {
          return averageAge >= lower && averageAge <= upper;
        }
      }
    } else if (formula.startsWith('<')) {
      final value = double.tryParse(formula.substring(1).trim());
      if (value != null) {
        return averageAge < value;
      }
    } else if (formula.startsWith('>')) {
      final value = double.tryParse(formula.substring(1).trim());
      if (value != null) {
        return averageAge > value;
      }
    } else {
      final value = double.tryParse(formula);
      if (value != null) {
        return averageAge.round() == value.round();
      }
    }

    return false;
  }

  void _clearFilters() {
    setState(() {
      _activeFilters.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final displayedPreparedDances = _filteredDances;
    final displayedDances = displayedPreparedDances.map((preparedDance) => preparedDance.dance).toList();

    final isExpandedDanceInList = _expandedDanceId != null && displayedDances.any((d) => d.id == _expandedDanceId);

    // If the expanded dance ID is set but that dance is no longer in the list,
    // schedule a state update to nullify it after the build is complete.
    if (_expandedDanceId != null && !isExpandedDanceInList) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _expandedDanceId = null;
          });
        }
      });
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Dances',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                if (_activeFilters.isNotEmpty)
                  ElevatedButton(
                    onPressed: _clearFilters,
                    child: const Text('Remove All'),
                  ),
              ],
            ),
            const SizedBox(height: 16.0),
            TextField(
              controller: _searchController,
              focusNode: _focusNode,
              decoration: InputDecoration(
                labelText: 'Search & Filter Dances',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () => _addFilter(_searchController.text),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _liveFilter = value;
                });
              },
              onSubmitted: _addFilter,
            ),
            const SizedBox(height: 8.0),
            Wrap(
              spacing: 8.0,
              runSpacing: 4.0,
              children: _activeFilters
                  .map((filter) => Chip(
                        label: Text(filter),
                        onDeleted: () => _removeFilter(filter),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 16.0),
            if (isExpandedDanceInList)
              DanceDragTargetArea(
                dance: displayedDances.firstWhere((d) => d.id == _expandedDanceId),
                isExpanded: true,
                onExpand: () {},
                onCollapse: () {
                  setState(() {
                    _expandedDanceId = null;
                  });
                },
                danceService: widget.danceService,
                child: DanceCard(
                  key: _cardKeys.putIfAbsent(
                    _expandedDanceId!,
                    () => GlobalKey(),
                  ),
                  dance: displayedDances.firstWhere((d) => d.id == _expandedDanceId),
                  isExpanded: true,
                  onTap: () {
                    setState(() {
                      _expandedDanceId = null; // Collapse
                    });
                  },
                  choreographer: displayedPreparedDances.firstWhere((d) => d.dance.id == _expandedDanceId).choreographer,
                  averageAge: displayedPreparedDances.firstWhere((d) => d.dance.id == _expandedDanceId).averageAge,
                  assignedDancers: displayedPreparedDances.firstWhere((d) => d.dance.id == _expandedDanceId).assignedDancers,
                ),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 200.0,
                  crossAxisSpacing: 10.0,
                  mainAxisSpacing: 10.0,
                ),
                itemCount: displayedDances.length,
                itemBuilder: (context, index) {
                  final dance = displayedDances[index];
                  final cardKey = _cardKeys.putIfAbsent(dance.id, () => GlobalKey());
                  final bool isExpanded = _expandedDanceId == dance.id;
                  return DanceDragTargetArea(
                    dance: dance,
                    isExpanded: isExpanded,
                    onExpand: () {
                      setState(() {
                        _expandedDanceId = dance.id;
                      });
                    },
                    onCollapse: () {
                      setState(() {
                        _expandedDanceId = null;
                      });
                    },
                    danceService: widget.danceService,
                    child: DanceCard(
                      key: cardKey,
                      dance: dance,
                      isExpanded: isExpanded,
                      onTap: () {
                        setState(() {
                          _expandedDanceId = dance.id; // Expand
                        });
                      },
                      choreographer: displayedPreparedDances[index].choreographer,
                      averageAge: displayedPreparedDances[index].averageAge,
                      assignedDancers: displayedPreparedDances[index].assignedDancers,
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}