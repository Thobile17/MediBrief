import 'package:flutter/material.dart';
import 'models.dart';
import 'new_patient_screen.dart';

// The administrator can correct a patient's information here.
// It opens the same form the nurse uses, in "edit" mode.
class EditPatientRecordsScreen extends StatefulWidget {
  const EditPatientRecordsScreen({super.key});

  @override
  State<EditPatientRecordsScreen> createState() =>
      _EditPatientRecordsScreenState();
}

class _EditPatientRecordsScreenState extends State<EditPatientRecordsScreen> {
  String searchText = '';

  // Opens the edit form, then redraws the list when we come back
  void editPatient(Patient p) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => NewPatientScreen(patient: p)),
    );

    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    // Keep only the patients that match what was typed
    List<Patient> shown = [];
    String search = searchText.toLowerCase();
    for (var p in patients) {
      if (p.name.toLowerCase().contains(search) ||
          p.recordNumber.toLowerCase().contains(search)) {
        shown.add(p);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Patient Records'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search by name or record number',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.blue.shade50,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.blue.shade100),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Tap a patient to correct their information. Changes are logged.',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ),
          ),
          Expanded(
            child: shown.isEmpty
                ? const Center(child: Text('No patients found'))
                : ListView.builder(
                    itemCount: shown.length,
                    itemBuilder: (context, index) {
                      var p = shown[index];
                      return Card(
                        child: ListTile(
                          leading: const Icon(Icons.person, color: Colors.blue),
                          title: Text(p.name),
                          subtitle: Text('${p.recordNumber}  •  ${p.ward}'),
                          trailing: const Icon(Icons.edit, color: Colors.blue),
                          onTap: () => editPatient(p),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}