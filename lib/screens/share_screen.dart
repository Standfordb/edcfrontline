
import 'package:flutter/material.dart';
import 'package:edc_frontline/services/report_service.dart';


class ShareScreen extends StatelessWidget {
  final String studioId;
  final String seasonId;
  late final ReportService _reportService;

  ShareScreen({super.key, required this.studioId, required this.seasonId}) {
    _reportService = ReportService(studioId: studioId, seasonId: seasonId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Share'),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            _reportService.shareSeasonSummary(ScaffoldMessenger.of(context), seasonId);
          },
          child: const Text('Share Active Season Summary'),
        ),
      ),
    );
  }
}
