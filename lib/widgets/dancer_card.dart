import 'package:flutter/material.dart';
import 'package:edc_frontline/models/dancer.dart';
import 'package:edc_frontline/utils/age_calculator.dart';

class DancerCard extends StatelessWidget {
  final Dancer dancer;
  final DateTime seasonStartDate;

  const DancerCard({
    super.key,
    required this.dancer,
    required this.seasonStartDate,
  });

  @override
  Widget build(BuildContext context) {
    final int age = AgeCalculator.calculateAge(dancer.dateOfBirth, seasonStartDate);

    return Chip(
      label: Text('${dancer.name} ($age)'),
    );
  }
}
