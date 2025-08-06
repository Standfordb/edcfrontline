import 'package:flutter/material.dart';
import 'package:edc_frontline/models/season.dart';
import 'package:edc_frontline/services/season_service.dart';

import 'package:edc_frontline/utils/app_router.dart';
import 'package:edc_frontline/widgets/stream_data_handler.dart';

class SeasonListScreen extends StatefulWidget {
  final String studioId;

  const SeasonListScreen({super.key, required this.studioId});

  @override
  State<SeasonListScreen> createState() => _SeasonListScreenState();
}

class _SeasonListScreenState extends State<SeasonListScreen> {
  late final SeasonService _seasonService;

  @override
  void initState() {
    super.initState();
    _seasonService = SeasonService(studioId: widget.studioId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Seasons'),
      ),
      body: StreamDataHandler<List<Season>>(
        stream: _seasonService.getSeasons(),
        builder: (context, seasons) {
          if (seasons.isEmpty) {
            return const Center(child: Text('No seasons found. Add a new season!'));
          }
          return ListView.builder(
            itemCount: seasons.length,
            itemBuilder: (context, index) {
              final season = seasons[index];
              return ListTile(
                title: Text(season.name),
                subtitle: Text(season.isActive ? 'Status: Active' : 'Status: Inactive'),
                leading: Icon(season.isActive ? Icons.check_circle : Icons.circle_outlined),
                onLongPress: () async {
                  if (!season.isActive) {
                    final scaffoldMessenger = ScaffoldMessenger.of(context);
                    await _seasonService.setActiveSeason(season.id);
                    scaffoldMessenger.showSnackBar(
                      SnackBar(content: Text('${season.name} set as active season')),
                    );
                  }
                },
                onTap: () {
                  Navigator.pushNamed(context, AppRouter.seasonFormRoute, arguments: {'season': season, 'studioId': widget.studioId});
                },
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () {
                        Navigator.pushNamed(context, AppRouter.seasonFormRoute, arguments: {'season': season, 'studioId': widget.studioId});
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () async {
                        await _seasonService.deleteSeason(season.id);
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
        errorMessage: 'Failed to load seasons.',
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, AppRouter.seasonFormRoute, arguments: {'studioId': widget.studioId});
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
