import 'package:flutter/material.dart';
import 'dart:async';
import 'package:edc_frontline/models/dance.dart';
import 'package:edc_frontline/models/dancer.dart';
import 'package:edc_frontline/services/dance_service.dart';
import 'package:edc_frontline/services/dancer_service.dart';


class SeasonSummaryCard extends StatefulWidget {
  final String studioId;
  final String seasonId;

  const SeasonSummaryCard({
    super.key,
    required this.studioId,
    required this.seasonId,
  });

  @override
  State<SeasonSummaryCard> createState() => _SeasonSummaryCardState();
}

class _SeasonSummaryCardState extends State<SeasonSummaryCard> {
  late DanceService _danceService;
  late DancerService _dancerService;

  late StreamSubscription<List<Dance>> _danceSubscription;
  late StreamSubscription<List<Dancer>> _dancerSubscription;

  List<Dance> _dances = [];
  List<Dancer> _dancers = [];

  int _totalDances = 0;
  Map<String, int> _danceTypeBreakdown = {};
  Map<String, int> _danceGenreBreakdown = {};
  int _totalDancers = 0;
  int _unplacedDancers = 0;

  @override
  void initState() {
    super.initState();
    _danceService = DanceService(studioId: widget.studioId, seasonId: widget.seasonId);
    _dancerService = DancerService(studioId: widget.studioId, seasonId: widget.seasonId);
    _listenToData();
  }

  @override
  void didUpdateWidget(covariant SeasonSummaryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.studioId != oldWidget.studioId || widget.seasonId != oldWidget.seasonId) {
      _danceService = DanceService(studioId: widget.studioId, seasonId: widget.seasonId);
      _dancerService = DancerService(studioId: widget.studioId, seasonId: widget.seasonId);
      _listenToData();
    }
  }

  void _listenToData() {
    _danceSubscription = _danceService.getDances().listen((dances) {
      if (!mounted) return;
      setState(() {
        _dances = dances;
        _calculateDanceStats();
        _calculateUnplacedDancers();
      });
    });

    _dancerSubscription = _dancerService.getDancers().listen((dancers) {
      if (!mounted) return;
      setState(() {
        _dancers = dancers;
        _totalDancers = dancers.length;
        _calculateUnplacedDancers();
      });
    });
  }

  @override
  void dispose() {
    _danceSubscription.cancel();
    _dancerSubscription.cancel();
    super.dispose();
  }

  void _calculateDanceStats() {
    _totalDances = _dances.length;
    _danceTypeBreakdown = {};
    _danceGenreBreakdown = {};

    for (var dance in _dances) {
      // Dance Type Breakdown
      String danceType = dance.category?.toDisplayString() ?? 'Unknown';
      _danceTypeBreakdown[danceType] = (_danceTypeBreakdown[danceType] ?? 0) + 1;

      // Dance Genre Breakdown
      _danceGenreBreakdown[dance.style ?? 'Unknown'] = (_danceGenreBreakdown[dance.style ?? 'Unknown'] ?? 0) + 1;
    }
  }

  void _calculateUnplacedDancers() {
    Set<String> dancersInDances = {};

    for (var dance in _dances) {
      for (var dancerId in dance.dancerIds) {
        dancersInDances.add(dancerId);
      }
    }
    
    _unplacedDancers = _dancers.length - dancersInDances.length;
  }

  Widget _buildStatCard(String title, String value) {
    return Card(
      elevation: 2.0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8.0),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBreakdownCard(String title, Map<String, int> breakdown) {
    return Card(
      elevation: 2.0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8.0),
            ...breakdown.entries.map((entry) => Text('${entry.key}: ${entry.value}')),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Season Summary',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16.0),
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Expanded(child: _buildStatCard('Total Dances', '$_totalDances')),
                    const SizedBox(width: 10.0),
                    Expanded(child: _buildStatCard('Total Dancers', '$_totalDancers')),
                    const SizedBox(width: 10.0),
                    Expanded(child: _buildStatCard('Dancers Not Placed', '$_unplacedDancers')),
                  ],
                ),
                const SizedBox(height: 10.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Expanded(child: _buildBreakdownCard('Dance Type Breakdown', _danceTypeBreakdown)),
                    const SizedBox(width: 10.0),
                    Expanded(child: _buildBreakdownCard('Dance Genre Breakdown', _danceGenreBreakdown)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
