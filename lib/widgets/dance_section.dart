import 'package:flutter/material.dart';
import 'package:edc_frontline/models/dance.dart';
import 'package:edc_frontline/widgets/dance_card.dart';
import 'package:edc_frontline/services/choreographer_service.dart';
import 'package:edc_frontline/services/dancer_service.dart';
import 'package:edc_frontline/services/dance_service.dart';
import 'package:edc_frontline/widgets/dance_drag_target_area.dart';

class DanceSection extends StatefulWidget {
  final List<Dance> dances;
  final ChoreographerService choreographerService;
  final DancerService dancerService;
  final DanceService danceService;
  

  const DanceSection({
    super.key,
    required this.dances,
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

  @override
  void dispose() {
    super.dispose();
  }

  void collapseExpandedDanceCard() {
    if (_expandedDanceId != null) {
      setState(() {
        _expandedDanceId = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dances',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16.0),
            TextField(
              decoration: InputDecoration(
                labelText: 'Search Dances',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 16.0),
            if (_expandedDanceId != null)
              DanceDragTargetArea(
                dance: widget.dances.firstWhere((d) => d.id == _expandedDanceId),
                isExpanded: true,
                onExpand: () {},
                onCollapse: () {
                  setState(() {
                    _expandedDanceId = null;
                  });
                },
                danceService: widget.danceService,
                child: DanceCard(
                  key: _cardKeys.putIfAbsent(_expandedDanceId!, () => GlobalKey()),
                  dance: widget.dances.firstWhere((d) => d.id == _expandedDanceId),
                  isExpanded: true,
                  onTap: () {
                    setState(() {
                      _expandedDanceId = null; // Collapse
                    });
                  },
                  choreographerService: widget.choreographerService,
                  dancerService: widget.dancerService,
                ),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 200.0, // Max width for each item
                  crossAxisSpacing: 10.0,
                  mainAxisSpacing: 10.0,
                ),
                itemCount: widget.dances.length,
                itemBuilder: (context, index) {
                  final dance = widget.dances[index];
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
                      choreographerService: widget.choreographerService,
                      dancerService: widget.dancerService,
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
