import 'package:share_plus/share_plus.dart';
import 'package:edc_frontline/models/season.dart';
import 'package:edc_frontline/models/dance.dart';
import 'package:edc_frontline/models/dancer.dart';
import 'package:edc_frontline/models/choreographer.dart';
import 'package:edc_frontline/services/dancer_service.dart';
import 'package:edc_frontline/services/choreographer_service.dart';

class ShareService {
  final DancerService _dancerService;
  final ChoreographerService _choreographerService;

  ShareService({required String studioId, required String seasonId})
      : _dancerService = DancerService(studioId: studioId, seasonId: seasonId),
        _choreographerService = ChoreographerService(studioId: studioId, seasonId: seasonId);

  Future<void> shareSeasonSummary(
    Season season,
    List<Dance> dances,
    Map<String, int> categoryCounts,
    {bool includeDancerNames = true,
    bool includeSongTitles = true,}
  ) async {
    String summary = '${season.name} Season Summary\n\n';
    summary += 'Total Dances: ${dances.length}\n';
    categoryCounts.forEach((category, count) {
      summary += '$category: $count\n';
    });

    summary += '\n--- Dances ---\n';
    for (var dance in dances) {
      summary += '\nTitle: ${dance.title}\n';
      final choreographer = dance.choreographerId != null ? await _choreographerService.getChoreographerById(dance.choreographerId!) : null;
      summary += 'Choreographer: ${choreographer?.name ?? 'Unknown'}\n';
      summary += 'Style: ${dance.style ?? 'N/A'}';
      if (includeSongTitles) {
        summary += 'Song: ${dance.songTitle ?? 'N/A'} (${dance.songLength ?? 'N/A'})';
      }
      summary += 'Category: ${dance.category?.toDisplayString() ?? 'N/A'}\n';
      if (includeDancerNames) {
        final dancers = await _dancerService.getDancerByIds(dance.dancerIds);
        final dancerNames = dancers.map((d) => d.name).join(', ');
        summary += 'Dancers: ${dancerNames.isNotEmpty ? dancerNames : 'None'}\n';
      }
    }
    await Share.share(summary, subject: '${season.name} Season Summary');
  }

  Future<void> shareDanceDetails(
    Dance dance,
    Choreographer choreographer,
    List<Dancer> assignedDancers,
  ) async {
    String details = 'Dance: ${dance.title}\n';
    details += 'Choreographer: ${choreographer.name}\n';
    details += 'Style: ${dance.style ?? 'N/A'}\n';
    details += 'Song: ${dance.songTitle ?? 'N/A'} (${dance.songLength ?? 'N/A'})';
    details += 'Category: ${dance.category?.toDisplayString() ?? 'N/A'}\n';
    details += 'Dancers (${assignedDancers.length}):\n';
    for (var dancer in assignedDancers) {
      details += '- ${dancer.name}\n';
    }
    await Share.share(details, subject: '${dance.title} Details');
  }

  Future<void> shareDancerRoutineList(
    Dancer dancer,
    List<Dance> dances,
  ) async {
    String details = '${dancer.name}\'s Routines\n\n';
    if (dances.isEmpty) {
      details += 'No routines assigned.';
    } else {
      for (var dance in dances) {
        details += '- ${dance.title} (${dance.style})\n';
      }
    }
    await Share.share(details, subject: '${dancer.name}\'s Routines');
  }

  Future<void> shareChoreographerRoutineList(
    Choreographer choreographer,
    List<Dance> dances,
  ) async {
    String details = '${choreographer.name}\'s Choreographed Dances\n\n';
    if (dances.isEmpty) {
      details += 'No dances choreographed.';
    } else {
      for (var dance in dances) {
        details += '- ${dance.title} (${dance.style})\n';
      }
    }
    await Share.share(details, subject: '${choreographer.name}\'s Dances');
  }
}