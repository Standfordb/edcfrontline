import 'package:flutter/material.dart';
import 'package:edc_frontline/models/dance.dart';
import 'package:edc_frontline/services/dance_service.dart';
import 'package:edc_frontline/services/share_service.dart';
import 'package:edc_frontline/services/choreographer_service.dart';
import 'package:edc_frontline/services/dancer_service.dart';
import 'package:edc_frontline/utils/app_router.dart';
import 'package:edc_frontline/widgets/stream_data_handler.dart';

class DanceListScreen extends StatefulWidget {
  final String studioId;
  final String seasonId;

  const DanceListScreen({super.key, required this.studioId, required this.seasonId});

  @override
  State<DanceListScreen> createState() => _DanceListScreenState();
}

class _DanceListScreenState extends State<DanceListScreen> {
  late final DanceService _danceService;
  late final ShareService _shareService;
  late final ChoreographerService _choreographerService;
  late final DancerService _dancerService;

  final TextEditingController _searchController = TextEditingController();
  String? _searchQuery;

  @override
  void initState() {
    super.initState();
    _danceService = DanceService(studioId: widget.studioId, seasonId: widget.seasonId);
    _shareService = ShareService(studioId: widget.studioId, seasonId: widget.seasonId);
    _choreographerService = ChoreographerService(studioId: widget.studioId, seasonId: widget.seasonId);
    _dancerService = DancerService(studioId: widget.studioId, seasonId: widget.seasonId);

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
        title: const Text('Dances'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search dances...',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.search),
              ),
            ),
          ),
        ),
      ),
      body: StreamDataHandler<List<Dance>>(
        stream: _danceService.getFilteredDances(_searchQuery),
        builder: (context, dances) {
          if (dances.isEmpty) {
            return const Center(child: Text('No dances found. Add a new dance!'));
          }
          return ListView.builder(
            itemCount: dances.length,
            itemBuilder: (context, index) {
              final dance = dances[index];
              return ListTile(
                title: Text(dance.title),
                subtitle: Text('Style: ${dance.style ?? 'N/A'} - Category: ${dance.category?.toDisplayString() ?? 'N/A'}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.share),
                      onPressed: () async {
                        final choreographer = dance.choreographerId != null ? await _choreographerService.getChoreographerById(dance.choreographerId!) : null;
                        final assignedDancers = await _dancerService.getDancerByIds(dance.dancerIds);
                        if (choreographer != null) {
                          _shareService.shareDanceDetails(dance, choreographer, assignedDancers);
                        }
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () async {
                        await _danceService.deleteDance(dance.id);
                      },
                    ),
                  ],
                ),
                onTap: () {
                  Navigator.pushNamed(context, AppRouter.danceFormRoute, arguments: {'dance': dance, 'studioId': widget.studioId, 'seasonId': widget.seasonId});
                },
              );
            },
          );
        },
        errorMessage: 'Failed to load dances.',
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, AppRouter.danceFormRoute, arguments: {'studioId': widget.studioId, 'seasonId': widget.seasonId});
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
