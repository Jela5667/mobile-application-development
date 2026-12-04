class WeatherAlertModel {
  final String headline;
  final String msgType;
  final String severity;
  final String urgency;
  final String areas;
  final String category;
  final String event;
  final String note;
  final String effective;
  final String expires;
  final String desc;
  final String instruction;

  WeatherAlertModel({
    required this.headline,
    required this.msgType,
    required this.severity,
    required this.urgency,
    required this.areas,
    required this.category,
    required this.event,
    required this.note,
    required this.effective,
    required this.expires,
    required this.desc,
    required this.instruction,
  });

  factory WeatherAlertModel.fromJson(Map<String, dynamic> json) {
    return WeatherAlertModel(
      headline: json['headline'] ?? 'Weather Advisory',
      msgType: json['msgType'] ?? '',
      severity: json['severity'] ?? 'Moderate',
      urgency: json['urgency'] ?? 'Expected',
      areas: json['areas'] ?? '',
      category: json['category'] ?? 'Weather',
      event: json['event'] ?? 'Special Weather Statement',
      note: json['note'] ?? '',
      effective: json['effective'] ?? '',
      expires: json['expires'] ?? '',
      desc: json['desc'] ?? 'Please stay vigilant of changing weather conditions.',
      instruction: json['instruction'] ?? 'Follow guidance from local meteorology authorities.',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'headline': headline,
      'msgType': msgType,
      'severity': severity,
      'urgency': urgency,
      'areas': areas,
      'category': category,
      'event': event,
      'note': note,
      'effective': effective,
      'expires': expires,
      'desc': desc,
      'instruction': instruction,
    };
  }
}
