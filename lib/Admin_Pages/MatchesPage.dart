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

          // 🔄 Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // ❌ No data
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No matches found"));
          }

          // ✅ Filter only possible_match
          final matches = snapshot.data!.docs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return data['status'] == 'possible_match';
          }).toList();

          if (matches.isEmpty) {
            return const Center(child: Text("No matches found"));
          }

          return ListView.builder(
            itemCount: matches.length,
            itemBuilder: (context, index) {

              final doc = matches[index];
              final data = doc.data() as Map<String, dynamic>;

              final role = data['role'] ?? 'user';

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                elevation: 4,

                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),

                    // 🎨 COLOR BASED ON ROLE
                    gradient: LinearGradient(
                      colors: role == 'admin'
                          ? [Colors.blue.shade700, Colors.blue.shade400]
                          : [Colors.green.shade700, Colors.green.shade400],
                    ),
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // 🔖 ROLE + SCORE
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [

                          Text(
                            role.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          Text(
                            "Score: ${data['matchScore'] ?? 0}",
                            style: const TextStyle(
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 6),

                      // 🧾 DESCRIPTION
                      Text(
                        data['itemDescription'] ?? "",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),

                      const SizedBox(height: 6),

                      // 🚌 DETAILS
                      Text(
                        "Route: ${data['busRoute'] ?? '-'}",
                        style: const TextStyle(color: Colors.white70),
                      ),

                      Text(
                        "Bus: ${data['busNumber'] ?? '-'}",
                        style: const TextStyle(color: Colors.white70),
                      ),

                      const SizedBox(height: 10),

                      // ✅ ACTION BUTTONS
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
                                const SnackBar(content: Text("Rejected")),
                              );
                            },
                          ),

                          // ✅ APPROVE
                          IconButton(
                            icon: const Icon(Icons.check_circle, color: Colors.green),
                            onPressed: () async {

                              await doc.reference.update({
                                'status': 'approved',
                              });

                              await FirebaseFirestore.instance
                                  .collection('lost_reports')
                                  .doc(reportId)
                                  .update({
                                'status': 'approved',
                              });

                              Navigator.pop(context);

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Approved ✅")),
                              );
                            },
                          ),
                        ],
                      )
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