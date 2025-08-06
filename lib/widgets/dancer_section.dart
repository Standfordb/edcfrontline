import 'package:flutter/material.dart';
import 'package:edc_frontline/models/dancer.dart';
import 'package:edc_frontline/widgets/dancer_card.dart';
import 'package:edc_frontline/utils/age_calculator.dart';
import 'package:edc_frontline/utils/global_drag_state.dart';
import 'package:provider/provider.dart';

enum _SortType { name, age }

class DancerSection extends StatefulWidget {
  final List<Dancer> dancers;
  final DateTime seasonStartDate;

  const DancerSection({
    super.key,
    required this.dancers,
    required this.seasonStartDate,
  });

  @override
  State<DancerSection> createState() => _DancerSectionState();
}

class _DancerSectionState extends State<DancerSection> {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();
  final List<String> _activeFilters = [];
  String _liveFilter = '';

  // Sorting state
  _SortType _currentSortType = _SortType.name;
  bool _sortNameAscending = true;
  bool _sortAgeAscending = true;

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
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

  void _clearFilters() {
    setState(() {
      _activeFilters.clear();
    });
  }

  void _sortByName() {
    setState(() {
      if (_currentSortType == _SortType.name) {
        _sortNameAscending = !_sortNameAscending;
      } else {
        _currentSortType = _SortType.name;
        _sortNameAscending = true;
      }
    });
  }

  void _sortByAge() {
    setState(() {
      if (_currentSortType == _SortType.age) {
        _sortAgeAscending = !_sortAgeAscending;
      } else {
        _currentSortType = _SortType.age;
        _sortAgeAscending = true;
      }
    });
  }

  List<Dancer> get _filteredAndSortedDancers {
    List<Dancer> dancers = widget.dancers;

    // Apply active filters
    if (_activeFilters.isNotEmpty) {
      for (var filter in _activeFilters) {
        dancers = dancers.where((dancer) => _dancerContains(dancer, filter)).toList();
      }
    }

    // Apply live search filter
    if (_liveFilter.isNotEmpty) {
      dancers = dancers.where((dancer) => _dancerContains(dancer, _liveFilter)).toList();
    }

    // Apply sorting
    dancers.sort((a, b) {
      if (_currentSortType == _SortType.name) {
        final comparison = a.name.toLowerCase().compareTo(b.name.toLowerCase());
        return _sortNameAscending ? comparison : -comparison;
      } else {
        final ageA = AgeCalculator.calculateAge(a.dateOfBirth, widget.seasonStartDate);
        final ageB = AgeCalculator.calculateAge(b.dateOfBirth, widget.seasonStartDate);
        final comparison = ageA.compareTo(ageB);
        return _sortAgeAscending ? comparison : -comparison;
      }
    });

    return dancers;
  }

  bool _dancerContains(Dancer dancer, String query) {
    final lowerCaseQuery = query.toLowerCase().trim();
    final age = AgeCalculator.calculateAge(dancer.dateOfBirth, widget.seasonStartDate);

    if (lowerCaseQuery.startsWith('age:')) {
      final formula = lowerCaseQuery.substring(4).trim();
      if (formula.isEmpty) return false;

      final dancerAge = age.toDouble();

      if (formula.contains('-')) {
        final parts = formula.split('-');
        if (parts.length == 2) {
          final lower = double.tryParse(parts[0].trim());
          final upper = double.tryParse(parts[1].trim());
          if (lower != null && upper != null) {
            return dancerAge >= lower && dancerAge <= upper;
          }
        }
      } else if (formula.startsWith('<')) {
        final value = double.tryParse(formula.substring(1).trim());
        if (value != null) {
          return dancerAge < value;
        }
      } else if (formula.startsWith('>')) {
        final value = double.tryParse(formula.substring(1).trim());
        if (value != null) {
          return dancerAge > value;
        }
      } else {
        final value = double.tryParse(formula);
        if (value != null) {
          return dancerAge.round() == value.round();
        }
      }
    }

    final potentialAge = int.tryParse(lowerCaseQuery);
    if (potentialAge != null && age == potentialAge) {
      return true;
    }

    return dancer.name.toLowerCase().contains(lowerCaseQuery);
  }

  @override
  Widget build(BuildContext context) {
    final displayedDancers = _filteredAndSortedDancers;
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
                  'Dancers',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                Row(
                  children: [
                    if (_activeFilters.isNotEmpty)
                      TextButton(
                        onPressed: _clearFilters,
                        child: const Text('Remove All'),
                      ),
                    IconButton(
                      icon: const Icon(Icons.sort_by_alpha),
                      tooltip: 'Sort by Name',
                      color: _currentSortType == _SortType.name ? Theme.of(context).colorScheme.secondary : null,
                      onPressed: _sortByName,
                    ),
                    IconButton(
                      icon: const Icon(Icons.cake_outlined),
                      tooltip: 'Sort by Age',
                      color: _currentSortType == _SortType.age ? Theme.of(context).colorScheme.secondary : null,
                      onPressed: _sortByAge,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16.0),
            TextField(
              controller: _searchController,
              focusNode: _focusNode,
              decoration: InputDecoration(
                labelText: 'Search & Filter Dancers',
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
            Wrap(
              spacing: 8.0, // Horizontal spacing between chips
              runSpacing: 4.0, // Vertical spacing between lines of chips
              children: displayedDancers.map((dancer) {
                return Draggable<Dancer>(
                  data: dancer,
                  onDragStarted: () {
                    Provider.of<GlobalDragState>(context, listen: false).isDancerBeingDragged = true;
                  },
                  onDragEnd: (details) {
                    Provider.of<GlobalDragState>(context, listen: false).isDancerBeingDragged = false;
                  },
                  feedback: Material(
                    elevation: 4.0,
                    child: Chip(
                      label: Text(dancer.name),
                    ),
                  ),
                  childWhenDragging: Chip(
                    label: Text(dancer.name, style: TextStyle(color: Colors.grey)),
                  ),
                  child: DancerCard(dancer: dancer, seasonStartDate: widget.seasonStartDate),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
