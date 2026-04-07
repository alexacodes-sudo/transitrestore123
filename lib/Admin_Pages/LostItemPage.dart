import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'MatchesPage.dart';

class LostItemsPage extends StatefulWidget {
  const LostItemsPage({super.key});

  @override
  State<LostItemsPage> createState() => _LostItemsPageState();
}

class _LostItemsPageState extends State<LostItemsPage> {

  final routeController = TextEditingController();
  final busController = TextEditingController();
  final descController = TextEditingController();

  // ===================== MATCHING =====================
  Future<void> checkMatches(DocumentSnapshot adminReport) async {
    final adminData = adminReport.data() as Map<String, dynamic>;

    final query = await FirebaseFirestore.instance
        .collection('lost_reports')
        .where('status', isEqualTo: 'pending')
        .get();

    for (var doc in query.docs) {
      final userData = doc.data();

      String userDesc =
      (userData['itemDescription'] ?? "").toLowerCase();
      String adminDesc =
      (adminData['itemDescription'] ?? "").toLowerCase();

      if (userData['busNumber'] == adminData['busNumber'] &&
          userData['busRoute'] == adminData['busRoute'] &&
          (userDesc.contains(adminDesc) ||
              adminDesc.contains(userDesc))) {

        await doc.reference.update({
          'status': 'matched',
          'matchedWith': adminReport.id,
        });
      }
    }
  }

  // ===================== REPORT DIALOG =====================
  void _showReportDialog() {
    routeController.clear();
    busController.clear();
    descController.clear();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Report Found Item"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: routeController,
                decoration: const InputDecoration(hintText: "Bus Route"),
              ),
              TextField(
                controller: busController,
                decoration: const InputDecoration(hintText: "Bus Number"),
              ),
              TextField(
                controller: descController,
                decoration: const InputDecoration(hintText: "Item Description"),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () async {

                if (routeController.text.isEmpty ||
                    busController.text.isEmpty ||
                    descController.text.isEmpty) return;

                try {
                  final docRef = await FirebaseFirestore.instance
                      .collection('lost_reports')
                      .add({
                    'busRoute': routeController.text.trim(),
                    'busNumber': busController.text.trim(),
                    'itemDescription': descController.text.trim(),
                    'role': 'admin', // 🔥 important
                    'status': 'pending',
                    'createdAt': FieldValue.serverTimestamp(),
                  });

                  final doc = await docRef.get();

                  // 🔥 RUN MATCHING
                  await checkMatches(doc);

                  Navigator.pop(context);

                } catch (e) {
                  print("ERROR: $e");
                }
              },
              child: const Text("Submit"),
            )
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text("TransitRestore",
            style: TextStyle(color: Colors.black)),
      ),

      body: Column(
        children: [

          // ✅ REPORT BUTTON
          Padding(
            padding: const EdgeInsets.all(10),
            child: ElevatedButton(
              onPressed: _showReportDialog,
              child: const Text("Report Found Item"),
            ),
          ),

          // ===================== LIST =====================
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('lost_reports')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {

                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                      child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return const Center(child: Text("Error loading"));
                }

                final reports = snapshot.data!.docs;

                if (reports.isEmpty) {
                  return const Center(
                      child: Text("No reports yet."));
                }

                return ListView.builder(
                  itemCount: reports.length,
                  itemBuilder: (context, index) {

                    final report = reports[index];

                    return Card(
                      margin: const EdgeInsets.all(10),
                      child: ListTile(

                        title: Text(
                            report['itemDescription'] ?? "Item"),

                        subtitle: Text(
                          "Route: ${report['busRoute']}\n"
                              "Bus: ${report['busNumber']}",
                        ),

                        trailing: IconButton(
                          icon: const Icon(Icons.check_circle,
                              color: Colors.green),

                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => MatchesPage(
                                  reportId: report.id,
                                ),
                              ),
                            );
                          },
                        ),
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