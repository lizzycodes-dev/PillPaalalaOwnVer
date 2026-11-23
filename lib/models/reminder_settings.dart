class ReminderSettings {
  final bool enabled;
  final int gracePeriodMinutes;

  const ReminderSettings({this.enabled = true, this.gracePeriodMinutes = 15});

  factory ReminderSettings.fromMap(Map<String, dynamic>? data) {
    if (data == null) {
      return const ReminderSettings();
    }

    final rawGracePeriod = data['gracePeriodMinutes'];

    final gracePeriod =
        rawGracePeriod is int && [0, 5, 10, 15, 30, 60].contains(rawGracePeriod)
        ? rawGracePeriod
        : 15;

    return ReminderSettings(
      enabled: data['enabled'] is bool ? data['enabled'] as bool : true,
      gracePeriodMinutes: gracePeriod,
    );
  }

  Map<String, dynamic> toMap() {
    return {'enabled': enabled, 'gracePeriodMinutes': gracePeriodMinutes};
  }
}
