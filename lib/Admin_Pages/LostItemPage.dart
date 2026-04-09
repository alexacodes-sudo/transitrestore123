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

  // ================= CLEAN TEXT =================
  String cleanText(String text) {
    return text.toLowerCase().replaceAll(RegExp(r'[^a-z0-9 ]'), '').trim();
  }

  // ================= FILTER WORDS =================
  List<String> filterWords(List<String> words) {
    return words.where((w) => w.isNotEmpty).toList();
  }

  // ================= EXACT MATCH =================
  bool isWordMatch(List<String> userWords, List<String> adminWords) {
    return userWords.toSet().intersection(adminWords.toSet()).isNotEmpty;
  }

  // ================= MATCHING =================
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

      final data = doc.data() as Map<String, dynamic>;

      if (data['role'] == 'admin') continue;

      String userDesc = cleanText(data['itemDescription'] ?? "");
      String adminDesc = cleanText(adminData['itemDescription'] ?? "");

      String userBus = cleanText(data['busNumber'] ?? "");
      String adminBus = cleanText(adminData['busNumber'] ?? "");

      String userRoute = cleanText(data['busRoute'] ?? "");
      String adminRoute = cleanText(adminData['busRoute'] ?? "");

      List<String> userWords = filterWords(userDesc.split(" "));
      List<String> adminWords = filterWords(adminDesc.split(" "));

      bool wordMatch = isWordMatch(userWords, adminWords);
      bool sameBus = userBus == adminBus;
      bool sameRoute = userRoute == adminRoute;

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

  // ================= REPORT DIALOG =================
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
                  onPressed: isLoading ? null : () async {

                    if (FirebaseAuth.instance.currentUser == null) return;

                    if (routeController.text.isEmpty ||
                        busController.text.isEmpty ||
                        descController.text.isEmpty) return;

                    setStateDialog(() => isLoading = true);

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

                    await checkMatchesById(docRef.id);

                    Navigator.pop(context);

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Report Submitted")),
                    );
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
        backgroundColor: const Color(0xFF0D1B2A),
      ),

      backgroundColor: const Color(0xFF0A0F1C),

      body: Column(
        children: [

          const SizedBox(height: 10),

          ElevatedButton(
            onPressed: _showReportDialog,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1B263B),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: const Text("Report Found Item"),
          ),

          const SizedBox(height: 10),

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
                    final data = report.data() as Map<String, dynamic>;
                    final role = data['role'] ?? 'user';

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 5,

                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: role == 'admin'
                              ? const Color(0xFF0D1B2A) // 🟦 admin
                              : const Color(0xFF1B4332), // 🟩 user
                        ),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [

                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.black26,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    role.toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ),

                                IconButton(
                                  icon: const Icon(Icons.search, color: Colors.white),
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => MatchesPage(reportId: report.id),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),

                            const SizedBox(height: 8),

                            Text(
                              data['itemDescription'] ?? "",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            const SizedBox(height: 10),

                            Row(
                              children: [
                                const Icon(Icons.alt_route, color: Colors.white70, size: 16),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    data['busRoute'] ?? "-",
                                    style: const TextStyle(color: Colors.white70),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 4),

                            Row(
                              children: [
                                const Icon(Icons.directions_bus, color: Colors.white70, size: 16),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    data['busNumber'] ?? "-",
                                    style: const TextStyle(color: Colors.white70),
                                  ),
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
          ),
        ],
      ),
    );
  }
}