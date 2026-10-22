import 'package:flutter/material.dart';
import 'models.dart';
import 'ai_service.dart';
import 'firestore_service.dart';

// The New Patient Entry screen.
// patient == null  -> we are REGISTERING a new patient
// patient != null  -> we are EDITING that patient
class NewPatientScreen extends StatefulWidget {
  final Patient? patient;

  const NewPatientScreen({super.key, this.patient});

  @override
  State<NewPatientScreen> createState() => _NewPatientScreenState();
}

class _NewPatientScreenState extends State<NewPatientScreen> {
  // Our connection to Firestore
  final FirestoreService store = FirestoreService();

  // Notebooks for the text boxes
  final nameController = TextEditingController();
  final dobController = TextEditingController();
  final recordController = TextEditingController();
  final notesController = TextEditingController();
  final diagnosisController = TextEditingController();
  final medicationController = TextEditingController();
  final allergiesController = TextEditingController();
  final idController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final medicalAidController = TextEditingController();

  // The dropdown choices
  List<String> wards = [
    'Cardiology',
    'Orthopaedics',
    'Maternity',
    'General Medicine',
    'Paediatrics',
  ];
  List<String> genders = ['Not specified', 'Female', 'Male', 'Other'];

  // What is currently chosen in the dropdowns
  String selectedWard = 'Cardiology';
  String selectedGender = 'Not specified';

  // true while the patient is being saved
  bool isSaving = false;

  // The red message ('' means nothing to show)
  String errorMessage = '';

  // Are we editing an existing patient?
  bool get isEditing => widget.patient != null;

  @override
  void initState() {
    super.initState();

    // When editing, start with the patient's current information
    if (widget.patient != null) {
      Patient p = widget.patient!;
      nameController.text = p.name;
      dobController.text = p.dateOfBirth;
      recordController.text = p.recordNumber;
      notesController.text = p.notes;
      diagnosisController.text = p.diagnosis == 'Not recorded' ? '' : p.diagnosis;
      medicationController.text = p.medication == 'Not recorded' ? '' : p.medication;
      allergiesController.text =
          p.allergies == 'No allergies recorded' ? '' : p.allergies;
      idController.text = p.idNumber;
      phoneController.text = p.phoneNumber;
      addressController.text = p.address;
      medicalAidController.text = p.medicalAidNumber;

      selectedWard = p.ward;
      if (wards.contains(selectedWard) == false) {
        wards.add(selectedWard);
      }

      if (p.gender != '') {
        selectedGender = p.gender;
        if (genders.contains(selectedGender) == false) {
          genders.add(selectedGender);
        }
      }
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    dobController.dispose();
    recordController.dispose();
    notesController.dispose();
    diagnosisController.dispose();
    medicationController.dispose();
    allergiesController.dispose();
    idController.dispose();
    phoneController.dispose();
    addressController.dispose();
    medicalAidController.dispose();
    super.dispose();
  }

  // Is this record number already used by another patient?
  bool recordExists(String record) {
    for (var p in patients) {
      if (p.recordNumber == record) {
        return true;
      }
    }
    return false;
  }

  // Trims the text. If it is empty, gives back the fallback instead.
  String orDefault(String text, String fallback) {
    String cleaned = text.trim();
    if (cleaned == '') {
      return fallback;
    }
    return cleaned;
  }

  // A copy of the patient's information, so we can undo if saving fails
  Map<String, String> snapshotOf(Patient p) {
    return {
      'name': p.name,
      'dob': p.dateOfBirth,
      'ward': p.ward,
      'notes': p.notes,
      'diagnosis': p.diagnosis,
      'medication': p.medication,
      'allergies': p.allergies,
      'gender': p.gender,
      'idNumber': p.idNumber,
      'phone': p.phoneNumber,
      'address': p.address,
      'aid': p.medicalAidNumber,
    };
  }

  void restore(Patient p, Map<String, String> s) {
    p.name = s['name']!;
    p.dateOfBirth = s['dob']!;
    p.ward = s['ward']!;
    p.notes = s['notes']!;
    p.diagnosis = s['diagnosis']!;
    p.medication = s['medication']!;
    p.allergies = s['allergies']!;
    p.gender = s['gender']!;
    p.idNumber = s['idNumber']!;
    p.phoneNumber = s['phone']!;
    p.address = s['address']!;
    p.medicalAidNumber = s['aid']!;
  }

  bool sameSnapshot(Map<String, String> a, Map<String, String> b) {
    for (var key in a.keys) {
      if (a[key] != b[key]) {
        return false;
      }
    }
    return true;
  }

  // This runs when the big button is pressed
  void savePressed() async {
    String name = nameController.text.trim();
    String dob = dobController.text.trim();

    // Name and date of birth must be filled in
    if (name == '' || dob == '') {
      setState(() {
        errorMessage = 'Please enter the patient name and date of birth';
      });
      return;
    }

    setState(() {
      isSaving = true;
      errorMessage = '';
    });

    if (isEditing) {
      await saveEdits(name, dob);
    } else {
      await createNew(name, dob);
    }
  }

  // REGISTER a new patient
  Future<void> createNew(String name, String dob) async {
    String record = recordController.text.trim();

    // If no record number was typed, make one ourselves
    if (record == '') {
      int number = 1000 + patients.length;
      record = 'MB-$number';
      while (recordExists(record)) {
        number++;
        record = 'MB-$number';
      }
    }

    // Record numbers must be different for every patient
    if (recordExists(record)) {
      setState(() {
        isSaving = false;
        errorMessage = 'That record number already exists';
      });
      return;
    }

    String diagnosis = orDefault(diagnosisController.text, 'Not recorded');
    String medication = orDefault(medicationController.text, 'Not recorded');
    String allergies =
        orDefault(allergiesController.text, 'No allergies recorded');

    // The history starts with the registration itself
    List<HistoryEntry> history = [
      HistoryEntry(
        DateTime.now(),
        'Patient registered',
        'Registered in the $selectedWard ward by '
        '${loggedInName.isEmpty ? 'staff' : loggedInName}.',
      ),
    ];

    // ...and the clinical information the nurse typed in
    bool hasClinical = diagnosisController.text.trim() != '' ||
        medicationController.text.trim() != '' ||
        allergiesController.text.trim() != '';
    if (hasClinical) {
      history.add(
        HistoryEntry(
          DateTime.now(),
          'Clinical information recorded',
          'Diagnosis: $diagnosis. Medication: $medication. '
          'Allergies: $allergies.',
        ),
      );
    }

    // Make the new patient
    Patient newPatient = Patient(
      name,
      dob,
      record,
      selectedWard,
      notesController.text.trim(),
      diagnosis,
      medication,
      allergies,
      '', // doctor's note (the doctor writes it later)
      history,
    );

    // The optional contact and identification details
    if (selectedGender != 'Not specified') {
      newPatient.gender = selectedGender;
    }
    newPatient.idNumber = idController.text.trim();
    newPatient.phoneNumber = phoneController.text.trim();
    newPatient.address = addressController.text.trim();
    newPatient.medicalAidNumber = medicalAidController.text.trim();

    try {
      // Save to Firestore (does nothing when Firebase is switched off)
      await store.savePatient(newPatient);
      await store.addLog('Registered patient: $name');
    } catch (e) {
      debugPrint('Save patient error: $e');
      if (!mounted) return;
      setState(() {
        isSaving = false;
        errorMessage = 'Could not save the patient. Check your connection.';
      });
      return;
    }

    // Add to the list the app is working with
    patients.add(newPatient);

    // Ask the AI for a summary in the background (the doctor will see it)
    refreshSummary(newPatient);

    if (!mounted) return;
    AppFeedback.showSuccess(
      context,
      'Patient saved. The AI summary is being prepared for the doctor.',
    );
    Navigator.pop(context, newPatient);
  }

  // SAVE CHANGES to an existing patient
  Future<void> saveEdits(String name, String dob) async {
    Patient p = widget.patient!;

    // Remember the old information (to undo if saving fails)
    Map<String, String> before = snapshotOf(p);

    String diagnosis = orDefault(diagnosisController.text, 'Not recorded');
    String medication = orDefault(medicationController.text, 'Not recorded');
    String allergies =
        orDefault(allergiesController.text, 'No allergies recorded');

    // Add a history entry for every important thing that changed
    List<HistoryEntry> newEntries = [];
    if (diagnosis != p.diagnosis) {
      newEntries.add(HistoryEntry(
        DateTime.now(),
        'Diagnosis updated',
        'Diagnosis recorded as: $diagnosis.',
      ));
    }
    if (medication != p.medication) {
      newEntries.add(HistoryEntry(
        DateTime.now(),
        'Medication updated',
        'Current medication: $medication.',
      ));
    }
    if (allergies != p.allergies) {
      newEntries.add(HistoryEntry(
        DateTime.now(),
        'Allergies updated',
        'Known allergies: $allergies.',
      ));
    }

    // Apply the changes
    p.name = name;
    p.dateOfBirth = dob;
    p.ward = selectedWard;
    p.notes = notesController.text.trim();
    p.diagnosis = diagnosis;
    p.medication = medication;
    p.allergies = allergies;
    p.gender = selectedGender == 'Not specified' ? '' : selectedGender;
    p.idNumber = idController.text.trim();
    p.phoneNumber = phoneController.text.trim();
    p.address = addressController.text.trim();
    p.medicalAidNumber = medicalAidController.text.trim();
    p.history.addAll(newEntries);

    bool changed = sameSnapshot(before, snapshotOf(p)) == false;

    try {
      await store.savePatient(p);
      if (changed) {
        await store.addLog('Updated patient record: ${p.name}');
      }
    } catch (e) {
      debugPrint('Save changes error: $e');

      // Undo the changes we made in the app
      restore(p, before);
      for (var entry in newEntries) {
        p.history.remove(entry);
      }

      if (!mounted) return;
      setState(() {
        isSaving = false;
        errorMessage = 'Could not save the changes. Check your connection.';
      });
      return;
    }

    // The information changed, so the AI summary is made again
    if (changed) {
      refreshSummary(p);
    }

    if (!mounted) return;
    AppFeedback.showSuccess(context, 'Changes saved');
    Navigator.pop(context, p);
  }

  // One recipe for how our text boxes look
  InputDecoration boxStyle(String hint, {Widget? icon}) {
    return InputDecoration(
      hintText: hint,
      suffixIcon: icon,
      filled: true,
      fillColor: Colors.blue.shade50,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.blue.shade100),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.blue.shade100),
      ),
    );
  }

  // One recipe for the bold blue label above each box
  Widget label(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 2),
      child: Text(
        text,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.blue.shade700,
        ),
      ),
    );
  }

  // A small grey line under a label that explains what the box is for
  Widget helpText(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(color: Colors.grey, fontSize: 12),
      ),
    );
  }

  // One recipe for the box drawn around a dropdown
  BoxDecoration dropdownLook() {
    return BoxDecoration(
      color: Colors.blue.shade50,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.blue.shade100),
    );
  }

  // One recipe for a whole dropdown (so we do not repeat it)
  Widget dropdown(
    String value,
    List<String> options,
    void Function(String) onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: dropdownLook(),
      child: DropdownButton<String>(
        value: value,
        isExpanded: true,
        underline: Container(), // hides the default line
        items: options
            .map((o) => DropdownMenuItem(value: o, child: Text(o)))
            .toList(),
        onChanged: (newValue) {
          setState(() {
            // The ! means "trust me, this is not empty"
            onChanged(newValue!);
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue.shade700,
        title: Text(
          isEditing ? 'Edit Patient Information' : 'New Patient Entry',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // The light blue banner at the top
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade100,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.person_add_alt_1,
                        color: Colors.blue.shade700,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Manual Registration',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade700,
                            ),
                          ),
                          const Text(
                            'When you save, the AI prepares a summary for the doctor.',
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Full name
              label('Patient Full Name'),
              const SizedBox(height: 6),
              TextField(
                controller: nameController,
                decoration: boxStyle(
                  'e.g. Jameson Carter',
                  icon: const Icon(Icons.person_outline, color: Colors.grey),
                ),
              ),

              // Date of birth and record number side by side
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        label('Date of Birth'),
                        const SizedBox(height: 6),
                        TextField(
                          controller: dobController,
                          keyboardType: TextInputType.datetime,
                          decoration: boxStyle(
                            'YYYY-MM-DD',
                            icon: const Icon(
                              Icons.calendar_today,
                              color: Colors.grey,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        label('Medical Record No'),
                        const SizedBox(height: 6),
                        TextField(
                          controller: recordController,
                          // The record number cannot change once it exists
                          enabled: isEditing == false,
                          decoration: boxStyle('e.g. MB-92815'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Ward dropdown
              label('Ward'),
              helpText('The department where the patient is treated.'),
              dropdown(selectedWard, wards, (newValue) {
                selectedWard = newValue;
              }),

              // Notes
              label('Clinical Intake Notes'),
              helpText(
                'Why the patient came and what they reported. '
                'The AI uses these notes for the summary.',
              ),
              TextField(
                controller: notesController,
                maxLines: 4, // makes the box tall
                decoration: boxStyle(
                  'Enter any initial symptoms or priorities...',
                ),
              ),

              // Clinical information typed in by the nurse
              label('Diagnosis'),
              helpText('Known diagnosis or conditions (leave empty if none).'),
              TextField(
                controller: diagnosisController,
                decoration: boxStyle('e.g. Hypertension'),
              ),

              label('Current Medication'),
              helpText('Medicine the patient takes now, with the dose.'),
              TextField(
                controller: medicationController,
                maxLines: 2,
                decoration: boxStyle('e.g. Amlodipine 5 mg daily'),
              ),

              label('Known Allergies'),
              helpText('Leave empty if there are none.'),
              TextField(
                controller: allergiesController,
                decoration: boxStyle('e.g. Penicillin'),
              ),

              // Optional contact and identification details
              label('Contact and Identification (optional)'),
              helpText('Fill in what you have. You can leave these empty.'),
              dropdown(selectedGender, genders, (newValue) {
                selectedGender = newValue;
              }),
              const SizedBox(height: 10),
              TextField(
                controller: idController,
                keyboardType: TextInputType.number,
                decoration: boxStyle('ID number'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: boxStyle('Phone number'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: addressController,
                decoration: boxStyle('Address'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: medicalAidController,
                decoration: boxStyle('Medical aid number'),
              ),
              const SizedBox(height: 12),

              // The red error message
              Text(
                errorMessage,
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 12),

              // Save button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: isSaving ? null : savePressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade600,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    isSaving
                        ? 'Saving...'
                        : (isEditing ? 'Save Changes' : 'Create Patient Entry'),
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Cancel button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pop(context); // go back one screen
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.blue.shade700,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Cancel & Return',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}