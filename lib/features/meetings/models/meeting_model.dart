class Meeting {
  final String id;
  final String title;
  final DateTime date;
  final String minutes;
  final bool hasMinutes;

  Meeting({
    required this.id,
    required this.title,
    required this.date,
    this.minutes = '',
    this.hasMinutes = false,
  });
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'date': date.toIso8601String(),
      'minutes': minutes,
      'hasMinutes': hasMinutes,
    };
  }

  factory Meeting.fromMap(Map<String, dynamic> map) {
    return Meeting(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      date: DateTime.parse(map['date']),
      minutes: map['minutes'] ?? '',
      hasMinutes: map['hasMinutes'] ?? false,
    );
  }
}
