
import 'package:flutter/material.dart';
import 'package:edc_frontline/models/dance.dart';
import 'package:edc_frontline/models/dancer.dart';
import 'package:edc_frontline/models/choreographer.dart';
import 'package:edc_frontline/widgets/dancer_card.dart';
import 'package:edc_frontline/utils/global_drag_state.dart';
import 'package:provider/provider.dart';

class DanceCard extends StatelessWidget {
  final Dance dance;
  final bool isExpanded;
  final VoidCallback onTap;
  
  final Choreographer? choreographer;
  final int averageAge;
  final List<Dancer> assignedDancers;

  const DanceCard({
    super.key,
    required this.dance,
    required this.isExpanded,
    required this.onTap,
    this.choreographer,
    required this.averageAge,
    required this.assignedDancers,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 2.0,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                dance.title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4.0),
              Text(
                'Dancers: ${dance.dancerIds.length}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (isExpanded) ...[
                const SizedBox(height: 16.0),
                const Divider(),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.music_note),
                            title: Text('Song: ${dance.songTitle ?? 'N/A'}'),
                          ),
                          ListTile(
                            leading: const Icon(Icons.category),
                            title: Text('Style: ${dance.style ?? 'N/A'}'),
                          ),
                          ListTile(
                            leading: const Icon(Icons.label),
                            title: Text(
                                'Category: ${dance.category?.toDisplayString() ?? 'N/A'}'),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.person),
                            title: Text(
                                'Choreographer: ${choreographer?.name ?? 'N/A'}'),
                          ),
                          ListTile(
                            leading: const Icon(Icons.timer),
                            title: Text('Length: ${dance.songLength ?? 'N/A'}'),
                          ),
                          ListTile(
                            leading: const Icon(Icons.cake), // Icon for age
                            title: Text('Average Age: $averageAge'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16.0),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 8.0),
                  child: Text(
                    'Assigned Dancers:',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Wrap(
                    spacing: 8.0,
                    runSpacing: 4.0,
                    children: assignedDancers
                        .map((dancer) => Draggable<DancerDragData>(
                              data: DancerDragData(
                                  dancer: dancer, danceId: dance.id),
                              onDragStarted: () {
                                Provider.of<GlobalDragState>(context, listen: false).isDancerBeingDragged = true;
                                Provider.of<GlobalDragState>(context, listen: false).sourceDanceId = dance.id;
                              },
                              feedback: Material(
                                elevation: 4.0,
                                child: Chip(
                                  label: Text(dancer.name),
                                ),
                              ),
                              childWhenDragging: Chip(
                                label: Text(dancer.name,
                                    style: TextStyle(color: Colors.grey)),
                              ),
                              child: DancerCard(
                                dancer: dancer,
                                seasonStartDate:
                                    DateTime(DateTime.now().year + 1, 1, 1),
                              ),
                            ))
                        .toList(),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
