
class Patient {
  final String id;
  final String patientReference;
  final String fullName;
  final DateTime dateOfBirth;
  final String phoneNumber;
  final String address;

  Patient({
    required this.id,
    required this.patientReference,
    required this.fullName,
    required this.dateOfBirth,
    required this.phoneNumber,
    required this.address,
  }) {
    validate();
  }

  void validate() {
    if (patientReference.trim().isEmpty) {
      throw ArgumentError('Patient reference is required');
    }
    if (fullName.trim().isEmpty) {
      throw ArgumentError('Patient name is required');
    }
    if (dateOfBirth.isAfter(DateTime.now())) {
      throw ArgumentError('Date of birth cannot be in the future');
    }
    if (phoneNumber.trim().isEmpty) {
      throw ArgumentError('Phone number is required');
    }
    if (address.trim().isEmpty) {
      throw ArgumentError('Address is required');
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'patientReference': patientReference,
      'fullName': fullName,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'phoneNumber': phoneNumber,
      'address': address,
    };
  }

  factory Patient.fromMap(
    String id,
    Map<String, dynamic> data,
  ) {
    return Patient(
      id: id,
      patientReference: data['patientReference'] as String,
      fullName: data['fullName'] as String,
      dateOfBirth: DateTime.parse(data['dateOfBirth'] as String),
      phoneNumber: data['phoneNumber'] as String,
      address: data['address'] as String,
    );
  }
}
