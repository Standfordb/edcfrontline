import 'package:cloud_firestore/cloud_firestore.dart';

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
}
