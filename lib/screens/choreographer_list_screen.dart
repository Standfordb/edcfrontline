import 'package:flutter/material.dart';
import 'package:edc_frontline/models/choreographer.dart';
import 'package:edc_frontline/services/choreographer_service.dart';
import 'package:edc_frontline/services/dance_service.dart';
import 'package:edc_frontline/services/share_service.dart';
import 'package:edc_frontline/utils/app_router.dart';
import 'package:edc_frontline/widgets/stream_data_handler.dart';

class ChoreographerListScreen extends StatefulWidget {
  final String studioId;
  final String seasonId;

  const ChoreographerListScreen({super.key, required this.studioId, required this.seasonId});

  @override
  State<ChoreographerListScreen> createState() => _ChoreographerListScreenState();
}

class _ChoreographerListScreenState extends State<ChoreographerListScreen> {
  late final ChoreographerService _choreographerService;
  late final ShareService _shareService;
  late final DanceService _danceService;

  final TextEditingController _searchController = TextEditingController();
  String? _searchQuery;

  @override
  void initState() {
    super.initState();
    _choreographerService = ChoreographerService(studioId: widget.studioId, seasonId: widget.seasonId);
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
        title: const Text('Choreographers'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search choreographers...',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.search),
              ),
            ),
          ),
        ),
      ),
      body: StreamDataHandler<List<Choreographer>>(
        stream: _choreographerService.getFilteredChoreographers(_searchQuery),
        builder: (context, choreographers) {
          if (choreographers.isEmpty) {
            return const Center(child: Text('No choreographers found. Add a new choreographer!'));
          }
          return ListView.builder(
            itemCount: choreographers.length,
            itemBuilder: (context, index) {
              final choreographer = choreographers[index];
              return ListTile(
                title: Text(choreographer.name),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.share),
                      onPressed: () async {
                        final allDances = await _danceService.getDances().first;
                        final choreographerDances = allDances.where((dance) => dance.choreographerId == choreographer.id).toList();
                        _shareService.shareChoreographerRoutineList(choreographer, choreographerDances);
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () async {
                        await _choreographerService.deleteChoreographer(choreographer.id);
                      },
                    ),
                  ],
                ),
                onTap: () {
                  Navigator.pushNamed(context, AppRouter.choreographerFormRoute, arguments: {'choreographer': choreographer, 'studioId': widget.studioId, 'seasonId': widget.seasonId});
                },
              );
            },
          );
        },
        errorMessage: 'Failed to load choreographers.',
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, AppRouter.choreographerFormRoute, arguments: {'studioId': widget.studioId, 'seasonId': widget.seasonId});
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
