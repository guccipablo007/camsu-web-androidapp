enum AttendanceStatus { present, absent, onLeave }

class AttendanceRecord {
  final String id;
  final String meetingId;
  final String userId;
  final String userName;
  final AttendanceStatus status;

  AttendanceRecord({
    required this.id,
    required this.meetingId,
    required this.userId,
    required this.userName,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'meetingId': meetingId,
      'userId': userId,
      'userName': userName,
      'status': status.toString().split('.').last,
    };
  }

  factory AttendanceRecord.fromMap(Map<String, dynamic> map) {
    return AttendanceRecord(
      id: map['id'] ?? '',
      meetingId: map['meetingId'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      status: AttendanceStatus.values.firstWhere(
        (e) => e.toString().split('.').last == map['status'],
        orElse: () => AttendanceStatus.present,
      ),
    );
  }
}
