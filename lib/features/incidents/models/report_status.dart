enum ReportStatus {
  submitted,
  responding,
  resolved,
  cancelled;

  static ReportStatus fromString(String? status) {
    if (status == null) return ReportStatus.submitted;
    final s = status.toLowerCase();
    if (s.contains('submitted')) return ReportStatus.submitted;
    if (s.contains('responding') || s.contains('progress')) return ReportStatus.responding;
    if (s.contains('resolved') || s.contains('solved')) return ReportStatus.resolved;
    if (s.contains('cancelled') || s.contains('canceled')) return ReportStatus.cancelled;
    return ReportStatus.submitted;
  }
}

extension ReportStatusX on ReportStatus {
  String get label {
    switch (this) {
      case ReportStatus.submitted:
        return 'Submitted';
      case ReportStatus.responding:
        return 'Responding';
      case ReportStatus.resolved:
        return 'Resolved';
      case ReportStatus.cancelled:
        return 'Cancelled';
    }
  }

  int get stepIndex {
    switch (this) {
      case ReportStatus.submitted:
        return 0;
      case ReportStatus.responding:
        return 1;
      case ReportStatus.resolved:
        return 2;
      case ReportStatus.cancelled:
        return 3;
    }
  }
}
