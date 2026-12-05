enum SessionStatus { open, closed, reopened }

class OperationalSessionModel {
  final int id;
  final DateTime sessionDate;
  final String openedByName;
  final DateTime openedAt;
  final double openingCash;
  final String? closedByName;
  final DateTime? closedAt;
  final double expectedCash;
  final double? actualCash;
  final double? cashDifference;
  final SessionStatus status;
  final String? reopenReason;

  const OperationalSessionModel({
    required this.id,
    required this.sessionDate,
    required this.openedByName,
    required this.openedAt,
    required this.openingCash,
    this.closedByName,
    this.closedAt,
    required this.expectedCash,
    this.actualCash,
    this.cashDifference,
    required this.status,
    this.reopenReason,
  });

  bool get isOpen =>
      status == SessionStatus.open || status == SessionStatus.reopened;

  factory OperationalSessionModel.fromJson(Map<String, dynamic> json) {
    final rawStatus = json['status'] ?? 'open';
    final status = rawStatus == 'closed'
        ? SessionStatus.closed
        : rawStatus == 'reopened'
            ? SessionStatus.reopened
            : SessionStatus.open;

    return OperationalSessionModel(
      id: json['id'] ?? 0,
      sessionDate: DateTime.tryParse(json['session_date']?.toString() ?? '') ??
          DateTime.now(),
      openedByName: json['opened_by_name'] ?? 'KASIR-01',
      openedAt: DateTime.tryParse(json['opened_at']?.toString() ?? '') ??
          DateTime.now(),
      openingCash: (json['opening_cash'] as num?)?.toDouble() ?? 0,
      closedByName: json['closed_by_name'],
      closedAt: json['closed_at'] != null
          ? DateTime.tryParse(json['closed_at'].toString())
          : null,
      expectedCash: (json['expected_cash'] as num?)?.toDouble() ?? 0,
      actualCash: (json['actual_cash'] as num?)?.toDouble(),
      cashDifference: (json['cash_difference'] as num?)?.toDouble(),
      status: status,
      reopenReason: json['reopen_reason'],
    );
  }
}
