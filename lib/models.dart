// The classes and the FAKE data.
// When Firebase is on (see useFirebase below), the fake lists are replaced
// by the real data from Firestore as soon as someone logs in.

// SWITCH for the whole app.
// true  = login, patients, staff and logs use Firebase
// false = the app uses only the fake data in this file (a safe fallback)
const bool useFirebase = false;

// A person who can log in
class AppUser {
  String id = ''; // the Firebase user id ('' for the fake users)
  String name;
  String email;
  String password; // only fake users have one (Firebase never gives us passwords)
  String role; // 'Doctor', 'Nurse' or 'Administrator'
  bool active = true; // the administrator can switch this off

  AppUser(this.name, this.email, this.password, this.role);
}

// A booked appointment
class Appointment {
  DateTime date;
  String time; // for example '10:30 AM'
  String type;
  String reason;

  Appointment(this.date, this.time, this.type, this.reason);
}

// One event in a patient's medical history
// (for example: "Hypertension Diagnosed")
class HistoryEntry {
  DateTime date;
  String title;
  String detail;

  HistoryEntry(this.date, this.title, this.detail);
}

// A patient. The NURSE types in the information,
// the AI writes the summary, the DOCTOR reviews it.
class Patient {
  String id = ''; // the Firestore document id ('' = not saved yet)
  String name;
  String dateOfBirth;
  String recordNumber;
  String ward;
  String notes; // clinical intake notes (entered by the nurse)
  String diagnosis;
  String medication;
  String allergies;
  String doctorsNote; // written by the doctor (may say "Return in 4 weeks")
  List<HistoryEntry> history; // the medical history, oldest first

  // These are not in the constructor: they start empty
  // and are filled in later by the app.
  List<Appointment> appointments = []; // booked appointments

  // The AI summary and its review by a doctor
  String summary = ''; // the AI summary ('' = none yet)
  bool summaryReviewed = false; // true once a doctor has reviewed and saved it
  String summaryReviewedBy = ''; // the doctor who reviewed it
  String summaryTime = ''; // when the summary was made

  // Contact and identification (all optional)
  String gender = '';
  String idNumber = '';
  String address = '';
  String phoneNumber = '';
  String medicalAidNumber = '';

  // No longer used. Kept only so older screens still compile.
  String documentType = '';

  Patient(
    this.name,
    this.dateOfBirth,
    this.recordNumber,
    this.ward,
    this.notes,
    this.diagnosis,
    this.medication,
    this.allergies,
    this.doctorsNote,
    this.history,
  );
}

// Who is logged in right now.
// The login screen fills these in, the other screens read them.
String loggedInName = '';
String loggedInRole = '';

// Only three roles exist. Anything else (like the old 'healthcare_staff')
// becomes 'Nurse', the role with the fewest powers.
String cleanRole(String role) {
  if (role == 'Administrator' || role == 'Doctor') {
    return role;
  }
  return 'Nurse';
}

// Turns a date into words, for example: 21 September 2026
String dateToText(DateTime d) {
  List<String> months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  // d.month is 1 to 12, but a list starts counting at 0, so we subtract 1
  return '${d.day} ${months[d.month - 1]} ${d.year}';
}

// Fake staff (only used when useFirebase is false)
List<AppUser> users = [
  AppUser('Dr. Mbali Zungu', 'doctor@hospital.org', 'doctor123', 'Doctor'),
  AppUser('Nurse Lerato Mokoena', 'nurse@hospital.org', 'nurse123', 'Nurse'),
  AppUser('System Admin', 'admin@hospital.org', 'admin123', 'Administrator'),
];

// Builds the sample patients.
// Order of the details:
// name, date of birth, record number, ward, intake notes,
// diagnosis, medication, allergies, doctor's note, history
List<Patient> buildSamplePatients() {
  return [
    Patient(
      'Lethabo Kwape',
      '1968-04-12',
      'MB-000125',
      'Cardiology',
      'Checks blood pressure at home',
      'Hypertension',
      'Amlodipine 5 mg daily',
      'No allergies recorded',
      'Return in 4 weeks for a blood pressure review.',
      [
        HistoryEntry(
          DateTime(2025, 11, 5),
          'Routine Check-up',
          'Blood pressure slightly above normal.',
        ),
        HistoryEntry(
          DateTime(2026, 3, 12),
          'Initial Consultation',
          'Patient reported headaches and dizziness.',
        ),
        HistoryEntry(
          DateTime(2026, 3, 15),
          'Hypertension Diagnosed',
          'Amlodipine 5 mg prescribed.',
        ),
        HistoryEntry(
          DateTime(2026, 8, 24),
          'Follow-up Consultation',
          'Blood pressure remained elevated.',
        ),
      ],
    ),
    Patient(
      'Phindile Mdluli',
      '1992-09-03',
      'MB-000126',
      'Maternity',
      'Antenatal patient',
      'Gestational diabetes',
      'Metformin 500 mg twice daily',
      'Penicillin',
      'Return in 2 weeks for a glucose level review.',
      [
        HistoryEntry(
          DateTime(2026, 8, 10),
          'Antenatal Booking',
          'First antenatal visit completed.',
        ),
        HistoryEntry(
          DateTime(2026, 8, 28),
          'Gestational Diabetes Diagnosed',
          'Metformin 500 mg twice daily prescribed.',
        ),
      ],
    ),
    Patient(
      'Sipho Madonsela',
      '1974-01-25',
      'MB-000127',
      'Orthopaedics',
      'Physiotherapy twice a week',
      'Fractured left femur (healing)',
      'Ibuprofen 400 mg when needed',
      'No allergies recorded',
      'Return in 6 weeks for an X-ray and bone review.',
      [
        HistoryEntry(
          DateTime(2026, 8, 3),
          'Emergency Admission',
          'Fell from a ladder and fractured the left femur.',
        ),
        HistoryEntry(
          DateTime(2026, 8, 5),
          'Surgery',
          'Femur repaired with a metal plate.',
        ),
        HistoryEntry(
          DateTime(2026, 8, 12),
          'Discharged',
          'Sent home on crutches with a physiotherapy plan.',
        ),
      ],
    ),
    Patient(
      'Khutso Bapela',
      '2001-06-18',
      'MB-000128',
      'General Medicine',
      'Stable on inhaler',
      'Asthma',
      'Salbutamol inhaler when needed',
      'Latex',
      '', // no follow-up request in the note
      [], // no history yet
    ),
  ];
}

// The patients the app is working with.
// With Firebase on, this list is filled from Firestore when someone logs in.
List<Patient> patients = buildSamplePatients();