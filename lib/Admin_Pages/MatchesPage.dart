import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MatchesPage extends StatelessWidget {
  final String reportId;

  const MatchesPage({super.key, required this.reportId});

  @override
  Widget build(BuildContext context) {

    final reportRef = FirebaseFirestore.instance
        .collection('lost_reports')
        .doc(reportId);

    return Scaffold(
      appBar: AppBar(title: const Text("Matches")),

      body: FutureBuilder<DocumentSnapshot>(
        future: reportRef.get(),
        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final current =
          snapshot.data!.data() as Map<String, dynamic>;

          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('lost_reports')
                .where('busNumber',
                isEqualTo: current['busNumber'])
                .snapshots(),
            builder: (context, snap) {

              if (!snap.hasData) {
                return const Center(
                    child: CircularProgressIndicator());
              }

              final matches = snap.data!.docs
                  .where((doc) => doc.id != reportId)
                  .toList();

              return ListView.builder(
                itemCount: matches.length,
                itemBuilder: (context, index) {

                  final match =
                  matches[index].data() as Map<String, dynamic>;

                  return Card(
                    child: ListTile(
                      title: Text(match['itemDescription']),
                      subtitle: Text(
                          "User: ${match['userEmail']}"),

                      trailing: IconButton(
                        icon: const Icon(Icons.check,
                            color: Colors.green),

                        // ✅ APPROVE MATCH
                        onPressed: () async {

                          await FirebaseFirestore.instance
                              .collection('lost_reports')
                              .doc(reportId)
                              .update({'status': 'matched'});

                          await FirebaseFirestore.instance
                              .collection('lost_reports')
                              .doc(matches[index].id)
                              .update({'status': 'matched'});

                          Navigator.pop(context);
                        },
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}