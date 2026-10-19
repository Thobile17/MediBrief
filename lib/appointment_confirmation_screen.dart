import 'package:flutter/material.dart';
import 'models.dart';

// CONFIRM APPOINTMENT SCREEN
// "Book Appointment" saves it to the patient's appointment list.
// This screen never changes which means it is a StatelessWidget.

class ConfirmAppointmentScreen extends StatelessWidget {
  // The details are handed over by the previous screen
  final Patient patient;
  final DateTime date;
  final String time;
  final String type;
  final String reason;

  const ConfirmAppointmentScreen({
    super.key,
    required this.patient,
    required this.date,
    required this.time,
    required this.type,
    required this.reason,
  });

  // Runs when "Book Appointment" is pressed
  void bookAppointment(BuildContext context) {
    // Make the appointment and add it to the patient's list
    Appointment newAppointment = Appointment(date, time, type, reason);
    patient.appointments.add(newAppointment);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Appointment booked')),
    );

    // Go back two screens: Confirm -> Assistant -> Home
    Navigator.pop(context);
    Navigator.pop(context);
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
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // The "AI" summary, built from the patient's details.
    String summary =
        "The patient's previous record indicates continued ${patient.diagnosis.toLowerCase()} monitoring. The latest medication recorded is ${patient.medication}.";

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue.shade700,
        title: const Text('Appointment'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Confirm Appointment',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade700,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                "Review the appointment suggested from the patient's medical record.",
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),

              // The green bar
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check, color: Colors.green.shade700, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'Appointment information ready',
                      style: TextStyle(color: Colors.green.shade800),
                    ),
                  ],
                ),
              ),

              infoBox('PATIENT', patient.name),
              infoBox('APPOINTMENT DATE', dateToText(date)),
              infoBox('APPOINTMENT TIME', time),
              infoBox('APPOINTMENT TYPE', type),
              infoBox('REASON', reason),

              // Heading for the AI summary
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.auto_awesome, color: Colors.blue.shade700, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    'AI PREPARATION SUMMARY',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // The summary box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade100),
                ),
                child: Text(summary, style: const TextStyle(height: 1.4)),
              ),
              const SizedBox(height: 24),

              // The two buttons side by side
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(context); // back to the Assistant
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.blue.shade700,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'CHANGE DETAILS',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          bookAppointment(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue.shade600,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'BOOK APPOINTMENT',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}