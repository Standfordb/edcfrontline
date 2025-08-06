import 'package:flutter/material.dart';
import 'package:edc_frontline/models/dancer.dart';
import 'package:edc_frontline/services/dancer_service.dart';
import 'package:edc_frontline/services/share_service.dart';
import 'package:edc_frontline/services/dance_service.dart';

import 'package:edc_frontline/utils/app_router.dart';
import 'package:edc_frontline/widgets/stream_data_handler.dart';



class DancerListScreen extends StatefulWidget {
  final String studioId;
  final String seasonId;

  const DancerListScreen({super.key, required this.studioId, required this.seasonId});

  @override
  State<DancerListScreen> createState() => _DancerListScreenState();
}

class _DancerListScreenState extends State<DancerListScreen> {
  late final DancerService _dancerService;
  late final ShareService _shareService;
  late final DanceService _danceService;

  final TextEditingController _searchController = TextEditingController();
  String? _searchQuery;

  @override
  void initState() {
    super.initState();
    _dancerService = DancerService(studioId: widget.studioId, seasonId: widget.seasonId);
    _shareService = ShareService(studioId: widget.studioId, seasonId: widget.seasonId);
    _danceService = DanceService(studioId: widget.studioId, seasonId: widget.seasonId);

    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dancers'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search dancers...',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.search),
              ),
            ),
          ),
        ),
      ),
      body: StreamDataHandler<List<Dancer>>(
        stream: _dancerService.getFilteredDancers(_searchQuery),
        builder: (context, dancers) {
          if (dancers.isEmpty) {
            return const Center(child: Text('No dancers found. Add a new dancer!'));
          }
          return ListView.builder(
            itemCount: dancers.length,
            itemBuilder: (context, index) {
              final dancer = dancers[index];
              return ListTile(
                title: Text(dancer.name),
                subtitle: Text('Grade: ${dancer.schoolGrade}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.share),
                      onPressed: () async {
                        final allDances = await _danceService.getDances().first;
                        final dancerDances = allDances.where((dance) => dance.dancerIds.contains(dancer.id)).toList();
                        _shareService.shareDancerRoutineList(dancer, dancerDances);
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () async {
                        await _dancerService.deleteDancer(dancer.id);
                      },
                    ),
                  ],
                ),
                onTap: () {
                  Navigator.pushNamed(context, AppRouter.dancerFormRoute, arguments: {'dancer': dancer, 'studioId': widget.studioId, 'seasonId': widget.seasonId});
                },
              );
            },
          );
        },
        errorMessage: 'Failed to load dancers.',
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, AppRouter.dancerFormRoute, arguments: {'studioId': widget.studioId, 'seasonId': widget.seasonId});
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
