import 'dart:io';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:edc_frontline/models/season.dart';
import 'package:edc_frontline/models/dance.dart';
import 'package:edc_frontline/models/dancer.dart';
import 'package:edc_frontline/models/choreographer.dart';

class PdfService {
  Future<File> generateSeasonReport(
      Season season,
      List<Dance> dances,
      List<Dancer> allDancers,
      List<Choreographer> allChoreographers,
      Map<String, int> categoryCounts,
      ) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Center(
            child: pw.Text(
              '${season.name} Season Report',
              style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.SizedBox(height: 20),
          pw.Text('Total Dances: ${dances.length}'),
          ...categoryCounts.entries.map(
                (entry) => pw.Text('${entry.key}: ${entry.value}'),
          ),
          pw.SizedBox(height: 20),
          pw.Header(level: 1, text: 'Dances Overview'),
          ...dances.map((dance) {
            final choreographer = allChoreographers.firstWhere(
                  (c) => c.id == dance.choreographerId,
              orElse: () => Choreographer(id: '', name: 'Unknown', studioId: '', seasonId: ''),
            );
            final assignedDancers = allDancers.where(
                  (dancer) => dance.dancerIds.contains(dancer.id),
            ).toList();

            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Title: ${dance.title}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.Text('Choreographer: ${choreographer.name}'),
                pw.Text('Style: ${dance.style}'),
                pw.Text('Song: ${dance.songTitle} (${dance.songLength})'),
                pw.Text('Category: ${dance.category}'),
                pw.Text('Dancers (${assignedDancers.length}):'),
                ...assignedDancers.map((d) => pw.Text('- ${d.name}')),
                pw.SizedBox(height: 10),
              ],
            );
          }),
          pw.SizedBox(height: 20),
          pw.Header(level: 1, text: 'Master Roster'),
          ...allDancers.map((dancer) => pw.Text('${dancer.name} (${dancer.schoolGrade})')),
        ],
      ),
    );

    final output = await getTemporaryDirectory();
    final file = File('${output.path}/season_report.pdf');
    await file.writeAsBytes(await pdf.save());
    return file;
  }
}
