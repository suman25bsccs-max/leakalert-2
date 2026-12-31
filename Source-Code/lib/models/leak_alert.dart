import 'dart:convert';

enum LeakSeverity { low, medium, high, critical }

enum LeakStatus { active, investigating, resolved }

class LeakAlert {
  const LeakAlert({
    required this.id,
    required this.location,
    required this.description,
    required this.severity,
    required this.status,
    required this.reportedAt,
  });

  final String id;
  final String location;
  final String description;
  final LeakSeverity severity;
  final LeakStatus status;
  final DateTime reportedAt;

  LeakAlert copyWith({
    String? id,
    String? location,
    String? description,
    LeakSeverity? severity,
    LeakStatus? status,
    DateTime? reportedAt,
  }) {
    return LeakAlert(
      id: id ?? this.id,
      location: location ?? this.location,
      description: description ?? this.description,
      severity: severity ?? this.severity,
      status: status ?? this.status,
      reportedAt: reportedAt ?? this.reportedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'location': location,
        'description': description,
        'severity': severity.name,
        'status': status.name,
        'reportedAt': reportedAt.toIso8601String(),
      };

  factory LeakAlert.fromJson(Map<String, dynamic> json) {
    return LeakAlert(
      id: json['id'] as String? ?? '',
      location: json['location'] as String? ?? 'Unknown location',
      description: json['description'] as String? ?? '',
      severity: LeakSeverity.values.firstWhere(
        (e) => e.name == json['severity'],
        orElse: () => LeakSeverity.medium,
      ),
      status: LeakStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => LeakStatus.active,
      ),
      reportedAt: DateTime.tryParse(json['reportedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  static String encodeList(List<LeakAlert> alerts) =>
      jsonEncode(alerts.map((a) => a.toJson()).toList());

  static List<LeakAlert> decodeList(String raw) {
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => LeakAlert.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
