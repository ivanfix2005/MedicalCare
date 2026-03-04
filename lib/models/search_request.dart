class SearchRequest {
  final String patientId;
  final List<String> serviceTypes;
  final DateTime startDate;
  final String duration; // "2-4 hours", "full-day", "24-hours"
  final String? recurringPattern;
  final String? timeOfDay; // "morning", "afternoon", "evening"
  final String? specialRequirements;

  SearchRequest({
    required this.patientId,
    required this.serviceTypes,
    required this.startDate,
    required this.duration,
    this.recurringPattern,
    this.timeOfDay,
    this.specialRequirements,
  });

  Map<String, dynamic> toJson() {
    return {
      'patientId': patientId,
      'serviceTypes': serviceTypes,
      'startDate': startDate.toIso8601String(),
      'duration': duration,
      'recurringPattern': recurringPattern,
      'timeOfDay': timeOfDay,
      'specialRequirements': specialRequirements,
    };
  }
}