import 'package:flutter/material.dart';
import 'models.dart';

// Medical history screen
// It is "Stateful" because the button switches between.

class MedicalHistoryScreen extends StatefulWidget {
  final Patient patient; // the patient this screen is about

  const MedicalHistoryScreen({super.key, required this.patient});

  @override
  State<MedicalHistoryScreen> createState() => _MedicalHistoryScreenState();
}

class _MedicalHistoryScreenState extends State<MedicalHistoryScreen> {
  // A light switch: false = show only the 3 latest events,
  //                 true  = show the complete history
  bool showAll = false;

  // The FAKE AI.
  // Builds the insight lines from the patient's details.
  String buildInsights() {
    var p = widget.patient;

    // Nothing in the history, so nothing to analyse
    if (p.history.length == 0) {
      return '• No records yet, so there is nothing to analyse.';
    }

    String text = '';
    text = text + '• Main diagnosis on record: ${p.diagnosis}.\n';
    text = text + '• Current medication: ${p.medication}.\n';
    text = text +
        '• ${p.history.length} entries recorded, from ${dateToText(p.history.first.date)} to ${dateToText(p.history.last.date)}.\n';

    if (p.doctorsNote != '') {
      text = text + "• Doctor's note: ${p.doctorsNote}";
    } else {
      text = text + '• No follow-up instruction on record.';
    }

    return text;
  }

  // One event on the timeline: a blue dot, a line, and the text.
  // isLast = true means this is the last event, so the line needs to stops here.
  Widget timelineEntry(HistoryEntry entry, bool isLast) {
    Color lineColor = Colors.blue.shade200;
    if (isLast == true) {
      lineColor = Colors.transparent; // invisible line
    }

    // A Stack puts widgets on top of each other.
    // The text goes first, and the dot is placed on top of it.
    return Stack(
      children: [
        // The text, with a blue line down its left side
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(left: 6),
          padding: const EdgeInsets.only(left: 20, bottom: 24),
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: lineColor, width: 2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dateToText(entry.date),
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
              const SizedBox(height: 2),
              Text(
                entry.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(entry.detail),
            ],
          ),
        ),

        // The blue dot, placed at the top left
        Positioned(
          left: 0,
          top: 2,
          child: Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: Colors.blue.shade700,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    var p = widget.patient;
    var all = p.history;

    // Decides which events to show
    List<HistoryEntry> shown = all;
    if (showAll == false && all.length > 3) {
      // sublist gives us a piece of the list: here, the last 3 entries
      shown = all.sublist(all.length - 3);
    }

    // Build the timeline: one widget for each event
    List<Widget> timeline = [];
    for (int i = 0; i < shown.length; i++) {
      bool isLast = (i == shown.length - 1);
      timeline.add(timelineEntry(shown[i], isLast));
    }

    // If there is no history at all, show a message instead
    if (all.length == 0) {
      timeline.add(
        const Text(
          'No history recorded for this patient yet.',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    // The button only makes sense when there are more than 3 events
    String buttonText = 'VIEW COMPLETE HISTORY';
    if (showAll == true) {
      buttonText = 'SHOW LATEST EVENTS ONLY';
    }

    // Build the list of things on the screen, from top to bottom
    List<Widget> items = [
      Text(
        'Medical History Insights',
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Colors.blue.shade700,
        ),
      ),
      const SizedBox(height: 6),
      const Text(
        'AI reviews previous patient records and highlights important information and changes.',
        style: TextStyle(color: Colors.grey),
      ),
      const SizedBox(height: 16),

      // The patient box
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blue.shade100),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'PATIENT',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              p.name,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              'Patient ID: ${p.recordNumber}',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),

      // The timeline
      Column(children: timeline),
      const SizedBox(height: 8),

      // The AI insights heading
      Row(
        children: [
          Icon(Icons.auto_awesome, color: Colors.blue.shade700, size: 18),
          const SizedBox(width: 6),
          Text(
            'AI INSIGHTS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade700,
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),

      // The AI insights box
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blue.shade100),
        ),
        child: Text(buildInsights(), style: const TextStyle(height: 1.5)),
      ),
      const SizedBox(height: 20),
    ];

    // Add the button only when there are more than 3 events
    if (all.length > 3) {
      items.add(
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: () {
              setState(() {
                showAll = !showAll; // flip true <-> false
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade600,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              buttonText,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue.shade700,
        title: const Text('Patient History'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: items,
          ),
        ),
      ),
    );
  }
}