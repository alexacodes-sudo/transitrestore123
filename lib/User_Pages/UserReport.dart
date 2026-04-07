import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../Signin&Resgisters/sign_in.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  final user = FirebaseAuth.instance.currentUser;

  final _routeController = TextEditingController();
  final _busNumberController = TextEditingController();
  final _itemDescController = TextEditingController();

  @override
  void dispose() {
    _routeController.dispose();
    _busNumberController.dispose();
    _itemDescController.dispose();
    super.dispose();
  }

  // ================= STATUS COLOR =================
  Color getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'matched':
        return Colors.blue;
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // ================= REPORT DIALOG =================
  void _showReportLostItemDialog() {

    _routeController.clear();
    _busNumberController.clear();
    _itemDescController.clear();

    showDialog(
      context: context,
      builder: (dialogContext) {

        bool isSubmitting = false;

        return StatefulBuilder(
          builder: (ctx, setDialogState) {

            return AlertDialog(
              backgroundColor: const Color(0xFF1A3040),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                'Report Lost Item',
                style: TextStyle(color: Colors.white),
              ),

              content: SingleChildScrollView(
                child: Column(
                  children: [

                    _inputField(
                      controller: _routeController,
                      hint: 'Bus Route',
                      icon: Icons.route,
                    ),

                    const SizedBox(height: 10),

                    _inputField(
                      controller: _busNumberController,
                      hint: 'Bus Number',
                      icon: Icons.directions_bus,
                    ),

                    const SizedBox(height: 10),

                    _inputField(
                      controller: _itemDescController,
                      hint: 'Item Description',
                      icon: Icons.description,
                      maxLines: 3,
                    ),
                  ],
                ),
              ),

              actions: [

                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),

                ElevatedButton(
                  onPressed: isSubmitting ? null : () async {

                    if (user == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("User not logged in")),
                      );
                      return;
                    }

                    if (_routeController.text.isEmpty ||
                        _busNumberController.text.isEmpty ||
                        _itemDescController.text.isEmpty) {

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Fill all fields")),
                      );
                      return;
                    }

                    setDialogState(() => isSubmitting = true);

                    try {

                      await FirebaseFirestore.instance
                          .collection('lost_reports')
                          .add({
                        'userId': user!.uid,
                        'userEmail': user!.email,
                        'busRoute': _routeController.text.trim(),
                        'busNumber': _busNumberController.text.trim(),
                        'itemDescription':_itemDescController.text.trim(),
                        'role': 'user',
                        'status': 'pending',
                        'createdAt': FieldValue.serverTimestamp(),
                      });

                      Navigator.pop(dialogContext);

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Report Submitted ✅")),
                      );

                    } catch (e) {

                      setDialogState(() => isSubmitting = false);

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Error: $e")),
                      );
                    }
                  },

                  child: isSubmitting
                      ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white))
                      : const Text('Submit'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ================= INPUT =================
  Widget _inputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white38),
        prefixIcon: Icon(icon, color: Colors.white70),
        filled: true,
        fillColor: const Color(0xFF0F2027),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  // ================= ACTION CARD =================
  Widget _actionCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 110,
        decoration: BoxDecoration(
          color: const Color(0xFF1A3040),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 8),
            Text(title,
                style: const TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );
  }

  // ================= MAIN =================
  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFF0F2027),

      appBar: AppBar(
        backgroundColor: const Color(0xFF203A43),
        title: const Text("TransitRestore"),
        actions: [

          // LOGOUT
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                    builder: (_) => const SignInPage()),
                    (route) => false,
              );
            },
          )
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text(
              "Hi, ${user?.email ?? 'User'}",
              style: const TextStyle(color: Colors.white),
            ),

            const SizedBox(height: 20),

            Row(
              children: [

                Expanded(
                  child: _actionCard(
                    icon: Icons.add,
                    title: 'New Report',
                    color: Colors.blue,
                    onTap: _showReportLostItemDialog,
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: _actionCard(
                    icon: Icons.local_shipping,
                    title: 'Delivery',
                    color: Colors.purple,
                    onTap: () {
                      Navigator.pushNamed(context, '/waiting');
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ================= REPORT LIST =================
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('lost_reports')
                    .where('userId', isEqualTo: user?.uid)
                    .orderBy('createdAt', descending: true)
                    .snapshots(),

                builder: (context, snapshot) {

                  if (!snapshot.hasData) {
                    return const Center(
                        child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data!.docs;

                  if (docs.isEmpty) {
                    return const Center(
                        child: Text("No reports yet",
                            style: TextStyle(color: Colors.white38)));
                  }

                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {

                      final data =
                      docs[index].data() as Map<String, dynamic>;

                      final status = data['status'] ?? 'pending';
                      final color = getStatusColor(status);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A3040),
                          borderRadius: BorderRadius.circular(15),
                        ),

                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [

                            Text(
                              data['itemDescription'] ?? "",
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            ),

                            const SizedBox(height: 5),

                            Text(
                              "Route: ${data['busRoute']}",
                              style: const TextStyle(
                                  color: Colors.white70),
                            ),

                            Text(
                              "Bus: ${data['busNumber']}",
                              style: const TextStyle(
                                  color: Colors.white70),
                            ),

                            const SizedBox(height: 8),

                            Text(
                              "Status: ${status.toUpperCase()}",
                              style: TextStyle(color: color),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}