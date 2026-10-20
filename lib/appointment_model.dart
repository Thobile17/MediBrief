
class Appointment {
  final String id;
  final String patientId;
  final DateTime appointmentDateTime;
  final String reason;
  final String status;

  static const allowedStatuses = {
    'Scheduled',
    'Completed',
    'Cancelled',
  };

  Appointment({
    required this.id,
    required this.patientId,
    required this.appointmentDateTime,
    required this.reason,
    required this.status,
  }) {
    validate();
  }

  void validate() {
    if (patientId.trim().isEmpty) {
      throw ArgumentError('Patient ID is required');
    }
    if (reason.trim().isEmpty) {
      throw ArgumentError('Appointment reason is required');
    }
    if (!allowedStatuses.contains(status)) {
      throw ArgumentError('Invalid appointment status');
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'appointmentDateTime':
          appointmentDateTime.toIso8601String(),
      'reason': reason,
      'status': status,
    };
  }

  factory Appointment.fromMap(
    String id,
    Map<String, dynamic> data,
  ) {
    return Appointment(
      id: id,
      patientId: data['patientId'] as String,
      appointmentDateTime: DateTime.parse(
        data['appointmentDateTime'] as String,
      ),
      reason: data['reason'] as String,
      status: data['status'] as String,
    );
  }
}
