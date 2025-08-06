import 'package:edc_frontline/models/dance.dart';
import 'package:flutter/material.dart';
import 'package:edc_frontline/services/season_service.dart';

import 'package:edc_frontline/services/dance_service.dart';
import 'package:edc_frontline/services/dancer_service.dart';
import 'package:edc_frontline/services/choreographer_service.dart';
import 'package:edc_frontline/services/pdf_service.dart';
import 'package:edc_frontline/services/share_service.dart';
import 'package:edc_frontline/screens/share_customization_screen.dart';
import 'package:edc_frontline/utils/app_router.dart';
import 'package:open_filex/open_filex.dart';
import 'package:collection/collection.dart';

class ReportService {
  final SeasonService _seasonService;
  final DanceService _danceService;
  final DancerService _dancerService;
  final ChoreographerService _choreographerService;
  final PdfService _pdfService = PdfService();
  final ShareService _shareService;

  ReportService({required String studioId, required String seasonId})
      : _seasonService = SeasonService(studioId: studioId),
        _danceService = DanceService(studioId: studioId, seasonId: seasonId),
        _dancerService = DancerService(studioId: studioId, seasonId: seasonId),
        _choreographerService = ChoreographerService(studioId: studioId, seasonId: seasonId),
        _shareService = ShareService(studioId: studioId, seasonId: seasonId);

  Future<void> shareSeasonSummary(ScaffoldMessengerState scaffoldMessenger, String? activeSeasonId) async {
    if (activeSeasonId == null) {
      scaffoldMessenger.showSnackBar(
        const SnackBar(content: Text('Please select an active season to share.')),
      );
      return;
    }

    final result = await Navigator.push(
      scaffoldMessenger.context,
      MaterialPageRoute(builder: (context) => const ShareCustomizationScreen()),
    );

    if (result != null && result is Map<String, bool>) {
      final bool includeDancerNames = result['includeDancerNames'] ?? true;
      final bool includeSongTitles = result['includeSongTitles'] ?? true;

      final activeSeason = (await _seasonService.getSeasons().first).firstWhereOrNull((season) => season.isActive);
      if (activeSeason == null) {
        scaffoldMessenger.showSnackBar(
          const SnackBar(content: Text('No active season found.')),
        );
        return;
      }
      final dances = await _danceService.getDances().first;

      final Map<String, int> categoryCounts = {
        'Solo': 0,
        'Duo': 0,
        'Trio': 0,
        'Small Group': 0,
        'Large Group': 0,
        'Line': 0,
        'Unknown': 0,
      };

      for (var dance in dances) {
        final categoryName = dance.category?.toDisplayString() ?? 'Unknown';
        categoryCounts[categoryName] = (categoryCounts[categoryName] ?? 0) + 1;
      }

      await _shareService.shareSeasonSummary(
        activeSeason,
        dances,
        categoryCounts,
        includeDancerNames: includeDancerNames,
        includeSongTitles: includeSongTitles,
      );

      scaffoldMessenger.showSnackBar(
        const SnackBar(content: Text('Season summary shared!')),
      );
    }
  }

  Future<void> generateReport(ScaffoldMessengerState scaffoldMessenger, String? activeSeasonId) async {
    if (activeSeasonId == null) {
      scaffoldMessenger.showSnackBar(
        const SnackBar(content: Text('Please select an active season to generate a report.')),
      );
      return;
    }

    final result = await Navigator.pushNamed(scaffoldMessenger.context, AppRouter.pdfCustomizationRoute);
    if (result != null && result is Map<String, bool>) {

      // Fetch all data needed for the report
      final activeSeason = (await _seasonService.getSeasons().first).firstWhereOrNull((season) => season.isActive);
      if (activeSeason == null) {
        scaffoldMessenger.showSnackBar(
          const SnackBar(content: Text('No active season found.')),
        );
        return;
      }
      final dances = await _danceService.getDances().first;
      final allDancers = await _dancerService.getDancers().first;
      final allChoreographers = await _choreographerService.getChoreographers().first;

      final assignedDancerIds = dances.expand((dance) => dance.dancerIds).toSet();
      allDancers.where((dancer) => !assignedDancerIds.contains(dancer.id)).toList();

      final Map<String, int> categoryCounts = {
        'Solo': 0,
        'Duo': 0,
        'Trio': 0,
        'Small Group': 0,
        'Large Group': 0,
        'Line': 0,
        'Unknown': 0,
      };

      for (var dance in dances) {
        final categoryName = dance.category?.toDisplayString() ?? 'Unknown';
        categoryCounts[categoryName] = (categoryCounts[categoryName] ?? 0) + 1;
      }

      final pdfFile = await _pdfService.generateSeasonReport(
        activeSeason,
        dances,
        allDancers,
        allChoreographers,
        categoryCounts,
        );

      OpenFilex.open(pdfFile.path);

      scaffoldMessenger.showSnackBar(
        SnackBar(content: Text('Report generated at ${pdfFile.path}')),
      );
    }
  }
}
