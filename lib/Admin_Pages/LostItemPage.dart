import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'MatchesPage.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LostItemsPage extends StatefulWidget {
  const LostItemsPage({super.key});

  @override
  State<LostItemsPage> createState() => _LostItemsPageState();
}

class _LostItemsPageState extends State<LostItemsPage> {

  final routeController = TextEditingController();
  final busController = TextEditingController();
  final descController = TextEditingController();

  // ================= SMART MATCH =================
  Future<void> checkMatchesById(String adminId) async {

    final adminDoc = await FirebaseFirestore.instance
        .collection('lost_reports')
        .doc(adminId)
        .get();

    final adminData = adminDoc.data() as Map<String, dynamic>;

    final query = await FirebaseFirestore.instance
        .collection('lost_reports')
        .get();

    for (var doc in query.docs) {

      final data = doc.data();

      // ❌ Skip admin reports
      if (data['role'] == 'admin') continue;

      String userDesc =
      (data['itemDescription'] ?? "").toLowerCase();

      String adminDesc =
      (adminData['itemDescription'] ?? "").toLowerCase();

      // 🔥 WORD MATCH (VERY IMPORTANT FIX)
      List userWords = userDesc.split(" ");
      List adminWords = adminDesc.split(" ");

      bool wordMatch =
      userWords.any((word) => adminWords.contains(word));

      bool sameBus =
          data['busNumber'] == adminData['busNumber'];

      bool sameRoute =
          data['busRoute'] == adminData['busRoute'];

      // ✅ MATCH CONDITION (LOOSE MATCH)
      if (wordMatch || sameBus || sameRoute) {

        await doc.reference.update({
          'status': 'possible_match',
          'matchedWith': adminId,
        });

        await adminDoc.reference.update({
          'status': 'possible_match',
        });
      }
    }
  }

  // ================= REPORT =================
  void _showReportDialog() {

    routeController.clear();
    busController.clear();
    descController.clear();

    showDialog(
      context: context,
      builder: (context) {

        bool isLoading = false;

        return StatefulBuilder(
          builder: (context, setStateDialog) {

            return AlertDialog(
              title: const Text("Report Found Item"),

              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  TextField(
                    controller: routeController,
                    decoration: const InputDecoration(
                        hintText: "Bus Route"),
                  ),

                  TextField(
                    controller: busController,
                    decoration: const InputDecoration(
                        hintText: "Bus Number"),
                  ),

                  TextField(
                    controller: descController,
                    decoration: const InputDecoration(
                        hintText: "Item Description"),
                  ),
                ],
              ),

              actions: [
                ElevatedButton(
                  onPressed: isLoading ? null : () async {

                    if (FirebaseAuth.instance.currentUser == null) {
                      print("NOT LOGGED IN");
                      return;
                    }

                    if (routeController.text.isEmpty ||
                        busController.text.isEmpty ||
                        descController.text.isEmpty) return;

                    setStateDialog(() => isLoading = true);

                    try {

                      final docRef = await FirebaseFirestore.instance
                          .collection('lost_reports')
                          .add({
                        'busRoute': routeController.text.trim(),
                        'busNumber': busController.text.trim(),
                        'itemDescription': descController.text.trim(),
                        'role': 'admin',
                        'status': 'pending',
                        'createdAt': FieldValue.serverTimestamp(),
                      });

                      // 🔥 RUN MATCHING AFTER CREATE
                      await checkMatchesById(docRef.id);

                      Navigator.pop(context);

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Report Submitted")),
                      );

                    } catch (e) {
                      print("ERROR: $e");
                      setStateDialog(() => isLoading = false);
                    }
                  },
                  child: isLoading
                      ? const CircularProgressIndicator()
                      : const Text("Submit"),
                )
              ],
            );
          },
        );
      },
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(
        title: const Text("Admin Lost Items"),
      ),

      body: Column(
        children: [

          ElevatedButton(
            onPressed: _showReportDialog,
            child: const Text("Report Found Item"),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('lost_reports')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),

              builder: (context, snapshot) {

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final reports = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: reports.length,
                  itemBuilder: (context, index) {

                    final report = reports[index];
                    final data =
                    report.data() as Map<String, dynamic>;

                    final role = data['role'] ?? 'user';

                    return ListTile(
                      title: Text(data['itemDescription'] ?? ""),

                      subtitle: Text(
                        "Route: ${data['busRoute']} | Bus: ${data['busNumber']}\n"
                            "Role: $role",
                      ),

                      trailing: IconButton(
                        icon: const Icon(Icons.search,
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