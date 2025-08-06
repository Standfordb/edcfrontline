import 'package:flutter/material.dart';
import 'package:edc_frontline/models/dance.dart';
import 'package:edc_frontline/services/choreographer_service.dart';
import 'package:edc_frontline/services/dancer_service.dart';
import 'package:edc_frontline/models/dancer.dart';
import 'package:edc_frontline/models/choreographer.dart';
import 'package:edc_frontline/widgets/dancer_card.dart';
import 'package:edc_frontline/utils/global_drag_state.dart';


class DanceCard extends StatelessWidget {
  final Dance dance;
  final bool isExpanded;
  final VoidCallback onTap;
  final ChoreographerService choreographerService;
  final DancerService dancerService;

  const DanceCard({
    super.key,
    required this.dance,
    required this.isExpanded,
    required this.onTap,
    required this.choreographerService,
    required this.dancerService,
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
                            title: FutureBuilder<Choreographer?>(
                              future: dance.choreographerId == null
                                  ? null
                                  : choreographerService
                                      .getChoreographerById(
                                          dance.choreographerId!),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return const CircularProgressIndicator();
                                }
                                if (snapshot.hasError) {
                                  return Text('Error: ${snapshot.error}');
                                }
                                final choreographer = snapshot.data;
                                return Text(
                                    'Choreographer: ${choreographer?.name ?? 'N/A'}');
                              },
                            ),
                          ),
                          ListTile(
                            leading: const Icon(Icons.timer),
                            title: Text('Length: ${dance.songLength ?? 'N/A'}'),
                          ),
                          ListTile(
                            leading: const Icon(Icons.cake), // Icon for age
                            title: FutureBuilder<int>(
                              future: calculateAverageAge(
                                  dance.dancerIds, dancerService),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return const CircularProgressIndicator();
                                }
                                if (snapshot.hasError) {
                                  return Text('Error: ${snapshot.error}');
                                }
                                final averageAge = snapshot.data ?? 0;
                                return Text('Average Age: $averageAge');
                              },
                            ),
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
                FutureBuilder<List<Dancer>>(
                  future: dancerService.getDancerByIds(dance.dancerIds),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const CircularProgressIndicator();
                    }
                    if (snapshot.hasError) {
                      return Text('Error: ${snapshot.error}');
                    }
                    final dancers = snapshot.data ?? [];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Wrap(
                        spacing: 8.0,
                        runSpacing: 4.0,
                        children: dancers
                            .map((dancer) => Draggable<DancerDragData>(
                                  data: DancerDragData(
                                      dancer: dancer, danceId: dance.id),
                                  onDragStarted: () {
                                    GlobalDragState.isDancerBeingDragged = true;
                                    GlobalDragState.sourceDanceId = dance.id;
                                  },
                                  onDragEnd: (details) {
                                    GlobalDragState.isDancerBeingDragged = false;
                                    GlobalDragState.sourceDanceId = null;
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
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

Future<int> calculateAverageAge(
    List<String> dancerIds, DancerService dancerService) async {
  if (dancerIds.isEmpty) {
    return 0;
  }

  final dancers = await dancerService.getDancerByIds(dancerIds);
  if (dancers.isEmpty) {
    return 0;
  }

  final now = DateTime.now();
  final upcomingYear = now.year + 1;
  final january1stUpcomingYear = DateTime(upcomingYear, 1, 1);

  int totalAge = 0;
  for (var dancer in dancers) {
    final dob = dancer.dateOfBirth.toDate();
    int age = january1stUpcomingYear.year - dob.year;
    if (january1stUpcomingYear.month < dob.month ||
        (january1stUpcomingYear.month == dob.month &&
            january1stUpcomingYear.day < dob.day)) {
      age--;
    }
    totalAge += age;
  }

  if (dancers.isEmpty) {
    return 0;
  }

  return (totalAge / dancers.length).round();
}
