import 'package:flutter/material.dart';
import 'models.dart';
import 'patient_profile_screen.dart';

// The list of all patients, with a search box
class PatientsScreen extends StatefulWidget {
  const PatientsScreen({super.key});

  @override
  State<PatientsScreen> createState() => _PatientsScreenState();
}

class _PatientsScreenState extends State<PatientsScreen> {
  String searchText = '';

  @override
  Widget build(BuildContext context) {
    // Keep only the patients that match what was typed
    List<Patient> shown = [];
    String search = searchText.toLowerCase();
    for (var p in patients) {
      if (p.name.toLowerCase().contains(search) ||
          p.recordNumber.toLowerCase().contains(search) ||
          p.ward.toLowerCase().contains(search)) {
        shown.add(p);
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue.shade700,
        title: const Text('Patients'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search by name, record number or ward',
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
          Expanded(
            child: shown.isEmpty
                ? const Center(child: Text('No patients found'))
                : ListView.builder(
                    itemCount: shown.length,
                    itemBuilder: (context, index) {
                      var p = shown[index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue.shade100,
                          child: Icon(Icons.person, color: Colors.blue.shade700),
                        ),
                        title: Text(
                          p.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text('${p.recordNumber}  •  ${p.ward}'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  PatientProfileScreen(patient: p),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}