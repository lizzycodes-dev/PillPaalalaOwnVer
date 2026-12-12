import 'package:flutter/material.dart';

import '../doses/todays_doses_screen.dart';

class MedicationAlarmScreen extends StatelessWidget {
  final String seniorId;
  final String seniorName;
  final String doseId;

  const MedicationAlarmScreen({
    super.key,
    required this.seniorId,
    required this.seniorName,
    required this.doseId,
  });

  @override
  Widget build(BuildContext context) => TodaysDosesScreen(
    seniorId: seniorId,
    seniorName: seniorName,
    seniorMode: true,
    alarmDoseId: doseId,
  );
}
