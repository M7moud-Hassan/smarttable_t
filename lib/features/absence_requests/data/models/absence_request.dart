enum AbsenceRequestStatus { pending, approved, rejected, cancelled }

class AbsenceRequest {
  const AbsenceRequest({
    required this.id,
    required this.date,
    required this.type,
    required this.typeText,
    required this.reason,
    required this.status,
    required this.statusText,
    required this.editable,
    required this.managerNote,
  });

  final int id;
  final DateTime date;
  final String type;
  final String typeText;
  final String reason;
  final AbsenceRequestStatus? status;
  final String statusText;
  final bool editable;
  final String managerNote;

  factory AbsenceRequest.fromJson(Map<String, dynamic> json) {
    return AbsenceRequest(
      id: json['id'] as int,
      date: DateTime.parse(json['date'] as String),
      type: json['absence_type'] as String,
      typeText: json['absence_type_text'] as String,
      reason: json['reason'] as String? ?? '',
      status: AbsenceRequestStatus.values.asNameMap()[json['status']],
      statusText: json['status_text'] as String,
      editable: json['editable'] == true,
      managerNote: json['manager_note'] as String? ?? '',
    );
  }
}

class AbsenceType {
  const AbsenceType({required this.value, required this.text});

  final String value;
  final String text;

  factory AbsenceType.fromJson(Map<String, dynamic> json) =>
      AbsenceType(value: json['value'] as String, text: json['text'] as String);
}

class AbsenceRequestList {
  const AbsenceRequestList({required this.requests, required this.types});

  final List<AbsenceRequest> requests;
  final List<AbsenceType> types;

  factory AbsenceRequestList.fromJson(Map<String, dynamic> json) {
    return AbsenceRequestList(
      requests: (json['absence_requests'] as List)
          .cast<Map<String, dynamic>>()
          .map(AbsenceRequest.fromJson)
          .toList(growable: false),
      types: (json['absence_types'] as List)
          .cast<Map<String, dynamic>>()
          .map(AbsenceType.fromJson)
          .toList(growable: false),
    );
  }
}

class AbsenceRequestDraft {
  const AbsenceRequestDraft({
    required this.date,
    required this.type,
    required this.reason,
  });

  final DateTime date;
  final String type;
  final String reason;

  Map<String, dynamic> toJson({AbsenceRequest? previous}) {
    final dateValue = _dateValue(date);
    return {
      if (previous == null || dateValue != _dateValue(previous.date))
        'date': dateValue,
      if (type != previous?.type) 'absence_type': type,
      if (reason.trim() != previous?.reason.trim()) 'reason': reason.trim(),
    };
  }

  String _dateValue(DateTime value) => value.toIso8601String().split('T').first;
}
