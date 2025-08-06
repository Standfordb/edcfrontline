import 'package:flutter/material.dart';
import 'package:edc_frontline/models/dancer.dart';
import 'package:edc_frontline/widgets/dancer_card.dart';
import 'package:edc_frontline/utils/global_drag_state.dart';
import 'package:provider/provider.dart';

class DancerSection extends StatelessWidget {
  final List<Dancer> dancers;
  final DateTime seasonStartDate;

  const DancerSection({
    super.key,
    required this.dancers,
    required this.seasonStartDate,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dancers',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16.0),
            TextField(
              decoration: InputDecoration(
                labelText: 'Search Dancers',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 16.0),
            Wrap(
              spacing: 8.0, // Horizontal spacing between chips
              runSpacing: 4.0, // Vertical spacing between lines of chips
              children: dancers.map((dancer) {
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
                  child: DancerCard(dancer: dancer, seasonStartDate: seasonStartDate),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
