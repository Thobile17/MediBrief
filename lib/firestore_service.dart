import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'models.dart';

// Everything that reads or writes Firestore is in this one file.
// Collections:  Users, Patients, Logs
// Every function does nothing when useFirebase is false.
class FirestoreService {
  // "get" means these are only looked up when needed
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  FirebaseAuth get _auth => FirebaseAuth.instance;

  // ------------------------------------------------------------
  // SMALL HELPERS
  // ------------------------------------------------------------

  // Turns anything into text. Uses the fallback when it is missing or empty.
  String _text(dynamic value, String fallback) {
    if (value == null) return fallback;
    String s = value.toString();
    if (s.trim() == '') return fallback;
    return s;
  }

  // Turns saved text back into a date
  DateTime _date(dynamic value) {
    return DateTime.tryParse((value ?? '').toString()) ?? DateTime.now();
  }

  // ------------------------------------------------------------
  // PATIENT  <->  Firestore document
  // ------------------------------------------------------------

  Map<String, dynamic> _patientToMap(Patient p) {
    List<Map<String, String>> historyList = [];
    for (var h in p.history) {
      historyList.add({
        'date': h.date.toIso8601String(),
        'title': h.title,
        'detail': h.detail,
      });
    }

    List<Map<String, String>> appointmentList = [];
    for (var a in p.appointments) {
      appointmentList.add({
        'date': a.date.toIso8601String(),
        'time': a.time,
        'type': a.type,
        'reason': a.reason,
      });
    }

    return {
      'name': p.name,
      'dateOfBirth': p.dateOfBirth,
      'recordNumber': p.recordNumber,
      'ward': p.ward,
      'notes': p.notes,
      'diagnosis': p.diagnosis,
      'medication': p.medication,
      'allergies': p.allergies,
      'doctorsNote': p.doctorsNote,
      'summary': p.summary,
      'summaryReviewed': p.summaryReviewed,
      'summaryReviewedBy': p.summaryReviewedBy,
      'summaryTime': p.summaryTime,
      'gender': p.gender,
      'idNumber': p.idNumber,
      'address': p.address,
      'phoneNumber': p.phoneNumber,
      'medicalAidNumber': p.medicalAidNumber,
      'history': historyList,
      'appointments': appointmentList,
    };
  }

  Patient _patientFromMap(String id, Map<String, dynamic> d) {
    List<HistoryEntry> history = [];
    var rawHistory = d['history'];
    if (rawHistory is List) {
      for (var h in rawHistory) {
        if (h is Map) {
          history.add(HistoryEntry(
            _date(h['date']),
            _text(h['title'], ''),
            _text(h['detail'], ''),
          ));
        }
      }
    }

    List<Appointment> appointments = [];
    var rawAppointments = d['appointments'];
    if (rawAppointments is List) {
      for (var a in rawAppointments) {
        if (a is Map) {
          appointments.add(Appointment(
            _date(a['date']),
            _text(a['time'], ''),
            _text(a['type'], ''),
            _text(a['reason'], ''),
          ));
        }
      }
    }

    // Patients created by the old test code have no record number,
    // so we make one from the document id.
    String shortId = id.length >= 5 ? id.substring(0, 5) : id;

    Patient p = Patient(
      _text(d['name'], 'Unknown'),
      _text(d['dateOfBirth'], ''),
      _text(d['recordNumber'], 'MB-$shortId'),
      _text(d['ward'], 'General Medicine'),
      _text(d['notes'], ''),
      _text(d['diagnosis'], 'Not recorded'),
      _text(d['medication'], 'Not recorded'),
      _text(d['allergies'], 'No allergies recorded'),
      _text(d['doctorsNote'], ''),
      history,
    );

    p.id = id;
    p.appointments = appointments;
    p.summary = _text(d['summary'], '');
    p.summaryReviewed = d['summaryReviewed'] == true;
    p.summaryReviewedBy = _text(d['summaryReviewedBy'], '');
    p.summaryTime = _text(d['summaryTime'], '');
    p.gender = _text(d['gender'], '');
    p.idNumber = _text(d['idNumber'], '');
    p.address = _text(d['address'], '');
    p.phoneNumber = _text(d['phoneNumber'], '');
    p.medicalAidNumber = _text(d['medicalAidNumber'], '');
    return p;
  }

  // ------------------------------------------------------------
  // PATIENTS
  // ------------------------------------------------------------

  // Loads every patient from Firestore into the app's patients list
  Future<void> loadPatients() async {
    if (useFirebase == false) return;

    QuerySnapshot<Map<String, dynamic>> snap =
        await _db.collection('Patients').get();

    List<Map<String, dynamic>> loaded = [];
    for (var doc in snap.docs) {
      Map<String, dynamic> data = doc.data();
      loaded.add({
        'sort': (data['addedOn'] ?? '').toString(),
        'patient': _patientFromMap(doc.id, data),
      });
    }

    // Oldest first (the home screen shows the newest first)
    loaded.sort((a, b) => (a['sort'] as String).compareTo(b['sort'] as String));

    patients.clear();
    for (var item in loaded) {
      patients.add(item['patient'] as Patient);
    }
  }

  // Saves a patient. A new patient (no id yet) is created, an old one is updated.
  Future<void> savePatient(Patient p) async {
    if (useFirebase == false) return;

    Map<String, dynamic> data = _patientToMap(p);
    String who = _auth.currentUser?.uid ?? 'unknown';

    if (p.id == '') {
      data['addedOn'] = DateTime.now().toIso8601String();
      data['createdByUserId'] = who;
      DocumentReference<Map<String, dynamic>> ref =
          await _db.collection('Patients').add(data);
      p.id = ref.id;
    } else {
      data['updatedByUserId'] = who;
      await _db
          .collection('Patients')
          .doc(p.id)
          .set(data, SetOptions(merge: true));
    }
  }

  // Adds the four sample patients to Firestore (skips ones that exist)
  Future<int> addSamplePatients() async {
    if (useFirebase == false) return 0;

    int added = 0;
    for (Patient sample in buildSamplePatients()) {
      bool exists = false;
      for (var p in patients) {
        if (p.recordNumber == sample.recordNumber) {
          exists = true;
        }
      }
      if (exists == false) {
        await savePatient(sample);
        patients.add(sample);
        added++;
      }
    }
    return added;
  }

  // ------------------------------------------------------------
  // USERS (the staff profiles in the 'Users' collection)
  // ------------------------------------------------------------

  // Loads every staff profile into the app's users list
  Future<void> loadUsers() async {
    if (useFirebase == false) return;

    QuerySnapshot<Map<String, dynamic>> snap =
        await _db.collection('Users').get();

    users.clear();
    for (var doc in snap.docs) {
      Map<String, dynamic> data = doc.data();
      AppUser u = AppUser(
        _text(data['username'], _text(data['email'], 'Unknown')),
        _text(data['email'], ''),
        '', // Firebase never gives us passwords
        cleanRole(_text(data['role'], '')),
      );
      u.id = doc.id;
      u.active = data['active'] != false;
      users.add(u);
    }
  }

  Future<void> setUserActive(String id, bool active) async {
    if (useFirebase == false || id == '') return;
    await _db.collection('Users').doc(id).update({'active': active});
  }

  // Removes the staff profile. Without a profile, the person cannot log in.
  Future<void> deleteUserProfile(String id) async {
    if (useFirebase == false || id == '') return;
    await _db.collection('Users').doc(id).delete();
  }

  // ------------------------------------------------------------
  // LOGS
  // ------------------------------------------------------------

  Future<void> addLog(String action) async {
    if (useFirebase == false) return;
    try {
      await _db.collection('Logs').add({
        'time': FieldValue.serverTimestamp(),
        'user': _auth.currentUser?.email ?? 'Unknown',
        'action': action,
      });
    } catch (e) {
      // A logging problem must never stop the app from working
    }
  }

  // The newest 200 log lines
  Future<List<Map<String, dynamic>>> getLogs() async {
    if (useFirebase == false) return [];

    QuerySnapshot<Map<String, dynamic>> snap = await _db
        .collection('Logs')
        .orderBy('time', descending: true)
        .limit(200)
        .get();

    List<Map<String, dynamic>> list = [];
    for (var doc in snap.docs) {
      list.add(doc.data());
    }
    return list;
  }
}