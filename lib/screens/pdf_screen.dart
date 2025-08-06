
import 'package:flutter/material.dart';
import 'package:edc_frontline/services/report_service.dart';


class PdfScreen extends StatelessWidget {
  final String studioId;
  final String seasonId;
  late final ReportService _reportService;

  PdfScreen({super.key, required this.studioId, required this.seasonId}) {
    _reportService = ReportService(studioId: studioId, seasonId: seasonId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Generate PDF'),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            _reportService.generateReport(ScaffoldMessenger.of(context), seasonId);
          },
          child: const Text('Generate PDF for Active Season'),
        ),
      ),
    );
  }
}
