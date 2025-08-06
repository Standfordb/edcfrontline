import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edc_frontline/services/dancer_service.dart';

class AgeCalculator {
  static int calculateAge(Timestamp dateOfBirth, DateTime seasonStartDate) {
    final dob = dateOfBirth.toDate();
    int age = seasonStartDate.year - dob.year;
    if (seasonStartDate.month < dob.month ||
        (seasonStartDate.month == dob.month && seasonStartDate.day < dob.day)) {
      age--;
    }
    return age;
  }

  static Future<int> calculateAverageAgeAsOfUpcomingYear(
      List<String> dancerIds, DancerService dancerService) async {
    if (dancerIds.isEmpty) {
      return 0;
    }

    final dancers = await dancerService.getDancerByIds(dancerIds);
    if (dancers.isEmpty) {
      return 0;
    }

    final now = DateTime.now();
    final upcomingYear = now.year + 1;
    final january1stUpcomingYear = DateTime(upcomingYear, 1, 1);

    int totalAge = 0;
    for (var dancer in dancers) {
      final dob = dancer.dateOfBirth.toDate();
      int age = january1stUpcomingYear.year - dob.year;
      if (january1stUpcomingYear.month < dob.month ||
          (january1stUpcomingYear.month == dob.month &&
              january1stUpcomingYear.day < dob.day)) {
        age--;
      }
      totalAge += age;
    }

    if (dancers.isEmpty) {
      return 0;
    }

    return (totalAge / dancers.length).round();
  }
}
