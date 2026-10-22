import 'package:flutter/material.dart';
import 'models.dart';
import 'ai_summary_screen.dart';
import 'medical_history_screen.dart';
import 'appointment_assistant_screen.dart';
import 'new_patient_screen.dart';
import 'firestore_service.dart';

// The hub for one patient.
// DOCTORS see the AI summary and can write the doctor's note.
// NURSES can edit the patient's information.
class PatientProfileScreen extends StatefulWidget {
  final Patient patient;

  const PatientProfileScreen({super.key, required this.patient});

  @override
  State<PatientProfileScreen> createState() => _PatientProfileScreenState();
}

class _PatientProfileScreenState extends State<PatientProfileScreen> {
  final FirestoreService store = FirestoreService();

  // Shows 'Not recorded yet' when a value is empty
  String valueOrNone(String value) {
    if (value.trim() == '') {
      return 'Not recorded yet';
    }
    return value;
  }

  // Opens another screen (summary, history, appointments, edit).
  // When we come back, we SAVE the patient, because that screen may have
  // changed something (a summary, an appointment...).
  void openScreen(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );

    try {
      await store.savePatient(widget.patient);
    } catch (e) {
      debugPrint('Save patient error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save the latest changes. Check your connection.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    if (mounted) {
      setState(() {});
    }
  }

  // The doctor writes or changes the doctor's note
  void editDoctorsNote() {
    TextEditingController noteController =
        TextEditingController(text: widget.patient.doctorsNote);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Doctor's Note"),
          content: TextField(
            controller: noteController,
            maxLines: 5,
            decoration: const InputDecoration(
              hintText: 'e.g. Return in 4 weeks for a blood pressure review.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                String note = noteController.text.trim();
                Navigator.pop(dialogContext);

                var p = widget.patient;
                String oldNote = p.doctorsNote;
                if (note == oldNote) return;

                // Change the note and add it to the medical history
                p.doctorsNote = note;
                HistoryEntry? entry;
                if (note != '') {
                  entry = HistoryEntry(DateTime.now(), "Doctor's note updated", note);
                  p.history.add(entry);
                }

                try {
                  await store.savePatient(p);
                  await store.addLog("Updated doctor's note for ${p.name}");
                } catch (e) {
                  debugPrint('Save note error: $e');
                  // Undo
                  p.doctorsNote = oldNote;
                  if (entry != null) {
                    p.history.remove(entry);
                  }
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Could not save the note. Check your connection.'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }

                if (mounted) {
                  setState(() {});
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  // A blue heading for a section
  Widget sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.blue.shade700,
        ),
      ),
    );
  }

  // A light blue box with a small grey label and a bold value
  Widget infoBox(String label, String value) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  // The AI summary box (shown to doctors)
  Widget summaryCard(Patient p) {
    Widget content;
    if (p.summary == '') {
      content = const Text(
        'No AI summary yet. Open the AI Patient Summary to create one.',
        style: TextStyle(color: Colors.grey),
      );
    } else {
      content = SelectableText(p.summary, style: const TextStyle(height: 1.4));
    }

    // The review status under the summary
    Widget status = const SizedBox();
    if (p.summary != '') {
      if (p.summaryReviewed) {
        status = Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text(
            'Reviewed by ${p.summaryReviewedBy}',
            style: TextStyle(
              color: Colors.green.shade800,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        );
      } else {
        status = Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text(
            'AI draft: awaiting your review',
            style: TextStyle(
              color: Colors.orange.shade900,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        );
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome, color: Colors.blue.shade700, size: 18),
              const SizedBox(width: 6),
              Text(
                'AI GENERATED SUMMARY',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          content,
          status,
        ],
      ),
    );
  }

  // A small grey note for nurses about the AI summary
  Widget nurseSummaryNote(Patient p) {
    String text = 'The AI summary is ready for the doctor.';
    if (p.summary == '') {
      text = 'The AI summary has not been made yet. The doctor can create it.';
    }
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.auto_awesome, color: Colors.blue.shade700, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12))),
        ],
      ),
    );
  }

  // A big full-width button (outlined = white with a blue border)
  Widget bigButton(String text, VoidCallback onPressed, bool outlined) {
    Widget button;
    if (outlined == true) {
      button = OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.blue.shade700,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
      );
    } else {
      button = ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue.shade600,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(width: double.infinity, height: 50, child: button),
    );
  }

  @override
  Widget build(BuildContext context) {
    var p = widget.patient;
    bool isDoctor = loggedInRole == 'Doctor';

    // One row for each booked appointment
    List<Widget> appointmentRows = [];
    for (var a in p.appointments) {
      appointmentRows.add(
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.event, color: Colors.blue.shade700),
          title: Text('${dateToText(a.date)} at ${a.time}'),
          subtitle: Text('${a.type}  •  ${a.reason}'),
        ),
      );
    }
    if (appointmentRows.isEmpty) {
      appointmentRows.add(
        const Text(
          'No appointments booked yet.',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    // The buttons. Doctors and nurses get different ones.
    List<Widget> buttons = [];
    if (isDoctor) {
      buttons.add(bigButton(
        'AI PATIENT SUMMARY',
        () => openScreen(AiSummaryScreen(patient: p)),
        false,
      ));
      buttons.add(bigButton(
        "EDIT DOCTOR'S NOTE",
        editDoctorsNote,
        true,
      ));
    } else {
      buttons.add(bigButton(
        'EDIT PATIENT INFORMATION',
        () => openScreen(NewPatientScreen(patient: p)),
        false,
      ));
    }
    buttons.add(bigButton(
      'BOOK FOLLOW-UP APPOINTMENT',
      () => openScreen(AppointmentAssistantScreen(patient: p)),
      true,
    ));
    buttons.add(bigButton(
      'MEDICAL HISTORY',
      () => openScreen(MedicalHistoryScreen(patient: p)),
      true,
    ));

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue.shade700,
        title: const Text('Patient Profile'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // The patient's name and record number
              Text(
                p.name,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Record number: ${p.recordNumber}',
                style: const TextStyle(color: Colors.grey),
              ),

              // Doctors see the AI summary first. Nurses see a small note.
              if (isDoctor) ...[
                const SizedBox(height: 14),
                summaryCard(p),
              ] else
                nurseSummaryNote(p),

              sectionTitle('PATIENT DETAILS'),
              infoBox('DATE OF BIRTH', valueOrNone(p.dateOfBirth)),
              infoBox('WARD', p.ward),
              infoBox('CLINICAL INTAKE NOTES', valueOrNone(p.notes)),

              sectionTitle('CLINICAL INFORMATION'),
              infoBox('DIAGNOSIS', valueOrNone(p.diagnosis)),
              infoBox('CURRENT MEDICATION', valueOrNone(p.medication)),
              infoBox('KNOWN ALLERGIES', valueOrNone(p.allergies)),
              infoBox("DOCTOR'S NOTE", valueOrNone(p.doctorsNote)),

              sectionTitle('CONTACT AND IDENTIFICATION'),
              infoBox('GENDER', valueOrNone(p.gender)),
              infoBox('ID NUMBER', valueOrNone(p.idNumber)),
              infoBox('PHONE NUMBER', valueOrNone(p.phoneNumber)),
              infoBox('ADDRESS', valueOrNone(p.address)),
              infoBox('MEDICAL AID NUMBER', valueOrNone(p.medicalAidNumber)),

              sectionTitle('APPOINTMENTS'),
              ...appointmentRows,

              const SizedBox(height: 20),

              // The buttons to everything else
              ...buttons,
            ],
          ),
        ),
      ),
    );
  }
}