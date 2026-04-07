import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MatchesPage extends StatelessWidget {
  final String reportId;

  const MatchesPage({super.key, required this.reportId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Possible Matches"),
        backgroundColor: const Color(0xFF203A43),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('lost_reports')
            .where('matchedWith', isEqualTo: reportId)
            .snapshots(),

        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No matches found"));
          }

          final matches = snapshot.data!.docs;

          return ListView.builder(
            itemCount: matches.length,
            itemBuilder: (context, index) {

              final doc = matches[index];
              final data = doc.data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.all(10),
                color: const Color(0xFF1A3040),

                child: Padding(
                  padding: const EdgeInsets.all(12),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // ================= USER INFO =================
                      Text(
                        data['itemDescription'] ?? "No description",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        "Route: ${data['busRoute'] ?? '-'}",
                        style: const TextStyle(color: Colors.white70),
                      ),

                      Text(
                        "Bus: ${data['busNumber'] ?? '-'}",
                        style: const TextStyle(color: Colors.white70),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        "User: ${data['userEmail'] ?? 'N/A'}",
                        style: const TextStyle(
                          color: Colors.white38,
                          fontSize: 12,
                        ),
                      ),

                      const SizedBox(height: 12),

                      // ================= ACTION BUTTONS =================
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [

                          // ❌ REJECT
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.red),

                            onPressed: () async {

                              await doc.reference.update({
                                'status': 'rejected',
                              });

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text("Rejected")),
                              );
                            },
                          ),

                          // ✅ APPROVE
                          IconButton(
                            icon: const Icon(Icons.check_circle,
                                color: Colors.green),

                            onPressed: () async {

                              try {

                                // 🔥 APPROVE USER REPORT
                                await doc.reference.update({
                                  'status': 'approved',
                                });

                                // 🔥 APPROVE ADMIN REPORT
                                await FirebaseFirestore.instance
                                    .collection('lost_reports')
                                    .doc(reportId)
                                    .update({
                                  'status': 'approved',
                                });

                                Navigator.pop(context);

                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text("Match Approved ✅")),
                                );

                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content: Text("Error: $e")),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}