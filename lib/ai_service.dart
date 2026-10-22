import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'models.dart';
import 'firestore_service.dart';

// ============================================================
// ai_service.dart: everything for the AI in one file
//   1. Settings (the model name)
//   2. GeminiService: talks to Gemini
//   3. patientToAiData: turns a Patient into data for Gemini
//   4. refreshSummary: makes a new summary in the background
//   5. AppFeedback: success / error / warning messages
// ============================================================

// ------------------------------------------------------------
// 1. SETTINGS
// If the AI says "model not found", change the name here.
// ------------------------------------------------------------
const String aiModelName = 'gemini-3.8-flash';

// ------------------------------------------------------------
// 2. GEMINI SERVICE
// ------------------------------------------------------------
class GeminiService {
  final GenerativeModel _model = FirebaseAI.googleAI().generativeModel(
    model: aiModelName,
  );

  // Generate a patient summary from the information the nurse entered
  Future<String> generatePatientSummary(
    Map<String, dynamic> patientData,
  ) async {
    if (patientData.isEmpty) {
      throw ArgumentError('Patient information cannot be empty.');
    }

    final prompt = '''
You are a clinical documentation assistant
for the MediBrief healthcare application.

Generate a concise, factual patient summary
using the supplied information.

Include these sections:

1. PATIENT OVERVIEW
2. MEDICAL HISTORY
3. CURRENT MEDICATIONS
4. ALLERGIES
5. RECENT VISITS
6. CLINICAL NOTES

Rules:
- Only use the information provided.
- Do not invent diagnoses or medications.
- Use "Not documented" for missing information.
- Do not provide medical advice.
- Do not recommend treatments.
- This summary requires review by healthcare staff.

PATIENT INFORMATION:
${jsonEncode(patientData)}
''';

    final response = await _model.generateContent([
      Content.text(prompt),
    ]);

    final summary = response.text;

    if (summary == null || summary.trim().isEmpty) {
      throw Exception('Gemini could not generate a summary.');
    }

    return summary.trim();
  }
}

// ------------------------------------------------------------
// 3. PATIENT -> AI DATA
// Turns a Patient into the information Gemini needs.
// We leave out the record number so less identifying data is sent.
// ------------------------------------------------------------
Map<String, dynamic> patientToAiData(Patient patient) {
  // Work out the age from the date of birth (written YYYY-MM-DD)
  String age = 'Not documented';
  DateTime? born = DateTime.tryParse(patient.dateOfBirth);
  if (born != null) {
    DateTime now = DateTime.now();
    int years = now.year - born.year;
    if (now.month < born.month ||
        (now.month == born.month && now.day < born.day)) {
      years--;
    }
    age = '$years';
  }

  // The medical history becomes a list of small maps
  List<Map<String, String>> historyList = [];
  for (var entry in patient.history) {
    historyList.add({
      'date': dateToText(entry.date),
      'event': entry.title,
      'detail': entry.detail,
    });
  }

  // The booked appointments too
  List<Map<String, String>> appointmentList = [];
  for (var appointment in patient.appointments) {
    appointmentList.add({
      'date': dateToText(appointment.date),
      'time': appointment.time,
      'type': appointment.type,
      'reason': appointment.reason,
    });
  }

  return {
    'name': patient.name,
    'age': age,
    'gender': patient.gender == '' ? 'Not documented' : patient.gender,
    'ward': patient.ward,
    'diagnosis': patient.diagnosis,
    'medications': patient.medication,
    'allergies': patient.allergies,
    'intakeNotes': patient.notes,
    'doctorsNote': patient.doctorsNote,
    'medicalHistory': historyList,
    'appointments': appointmentList,
  };
}

// ------------------------------------------------------------
// 4. REFRESH SUMMARY
// Called after a nurse saves a patient. It makes a new AI summary in the
// background, so it is ready on the doctor's screen. The doctor must
// review it again, so it is marked "not reviewed".
// ------------------------------------------------------------
Future<void> refreshSummary(Patient patient) async {
  if (useFirebase == false) return;

  try {
    String text = await GeminiService().generatePatientSummary(
      patientToAiData(patient),
    );

    patient.summary = text;
    patient.summaryReviewed = false;
    patient.summaryReviewedBy = '';
    patient.summaryTime = DateTime.now().toIso8601String();

    await FirestoreService().savePatient(patient);
    await FirestoreService().addLog('AI summary prepared for ${patient.name}');
  } catch (e) {
    // The nurse's work is already saved. The doctor can still press Generate.
    debugPrint('Automatic summary error: $e');
  }
}

// ------------------------------------------------------------
// 5. APP FEEDBACK (snackbar messages and the confirmation pop-up)
// ------------------------------------------------------------
class AppFeedback {
  // SUCCESS MESSAGE (green)
  static void showSuccess(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ERROR MESSAGE (red)
  static void showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // WARNING MESSAGE (orange)
  static void showWarning(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.orange,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // CONFIRMATION DIALOG (returns true if the user pressed Confirm)
  static Future<bool> showConfirmation(
    BuildContext context,
    String message,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirmation'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    return result ?? false;
  }
}