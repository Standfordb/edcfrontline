import 'package:flutter/material.dart';
import 'package:edc_frontline/models/studio_config.dart';
import 'package:edc_frontline/services/studio_config_service.dart';
import 'package:edc_frontline/utils/app_router.dart';
import 'package:edc_frontline/widgets/stream_data_handler.dart';

class StudioConfigScreen extends StatefulWidget {
  final String studioId;

  const StudioConfigScreen({super.key, required this.studioId});

  @override
  State<StudioConfigScreen> createState() => _StudioConfigScreenState();
}

class _StudioConfigScreenState extends State<StudioConfigScreen> {
  late final StudioConfigService _studioConfigService;
  StudioConfig? _currentConfig;

  @override
  void initState() {
    super.initState();
    _studioConfigService = StudioConfigService();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Studio Configuration'),
      ),
      body: StreamDataHandler<StudioConfig?>(
        stream: _studioConfigService.getStudioConfigById(widget.studioId),
        builder: (context, config) {
          if (config == null) {
            return const Center(child: Text('No studio configuration found.'));
          }
          _currentConfig = config; // Store config in state
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Studio Name: ${config.studioName}'),
                // TODO: Add form for editing configuration
              ],
            ),
          );
        },
        errorMessage: 'Failed to load studio configuration.',
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, AppRouter.studioSetupRoute, arguments: {'config': _currentConfig});
        },
        child: const Icon(Icons.edit),
      ),
    );
  }
}
