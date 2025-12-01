enum ProjectStatus { ongoing, completed }

class Project {
  final String id;
  final String title;
  final String description;
  final double budget;
  final double collected;
  final double disbursed;
  final ProjectStatus status;
  final DateTime startDate;
  final DateTime? endDate;
  final List<Map<String, dynamic>> disbursements;

  Project({
    required this.id,
    required this.title,
    required this.description,
    required this.budget,
    required this.collected,
    required this.disbursed,
    required this.status,
    required this.startDate,
    this.endDate,
    this.disbursements = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'budget': budget,
      'collected': collected,
      'disbursed': disbursed,
      'status': status.toString().split('.').last,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'disbursements': disbursements,
    };
  }

  factory Project.fromMap(Map<String, dynamic> map) {
    return Project(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      budget: (map['budget'] ?? 0.0).toDouble(),
      collected: (map['collected'] ?? 0.0).toDouble(),
      disbursed: (map['disbursed'] ?? 0.0).toDouble(),
      status: ProjectStatus.values.firstWhere(
        (e) => e.toString().split('.').last == map['status'],
        orElse: () => ProjectStatus.ongoing,
      ),
      startDate: DateTime.parse(map['startDate']),
      endDate: map['endDate'] != null ? DateTime.parse(map['endDate']) : null,
      disbursements: List<Map<String, dynamic>>.from(map['disbursements'] ?? []),
    );
  }
}
