import 'package:flutter/material.dart';
import 'models.dart';
import 'patient_profile_screen.dart';

// Every booked appointment, for every patient, soonest first
class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Collect every appointment together with the patient it belongs to
    List<Map<String, dynamic>> all = [];
    for (var p in patients) {
      for (var a in p.appointments) {
        all.add({'patient': p, 'appointment': a});
      }
    }

    // Sort by date, soonest first
    all.sort((x, y) {
      Appointment ax = x['appointment'];
      Appointment ay = y['appointment'];
      return ax.date.compareTo(ay.date);
    });

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue.shade700,
        title: const Text('Appointments'),
      ),
      body: all.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No appointments booked yet.',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          : ListView.builder(
              itemCount: all.length,
              itemBuilder: (context, index) {
                Patient p = all[index]['patient'];
                Appointment a = all[index]['appointment'];
                bool isPast = a.date.isBefore(DateTime.now());

                return ListTile(
                  leading: Icon(
                    Icons.event,
                    color: isPast ? Colors.grey : Colors.blue.shade700,
                  ),
                  title: Text(
                    p.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${dateToText(a.date)} at ${a.time}  •  ${a.type}'
                    '${isPast ? '  •  Past' : ''}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PatientProfileScreen(patient: p),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}