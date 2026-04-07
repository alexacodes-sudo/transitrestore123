import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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
                  onPressed: isSubmitting
                      ? null
                      : () async {
                    if (user == null) return;

                    if (_routeController.text.isEmpty ||
                        _busNumberController.text.isEmpty ||
                        _itemDescController.text.isEmpty) {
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
                        'itemDescription':
                        _itemDescController.text.trim(),
                        'status': 'pending',
                        'createdAt':
                        FieldValue.serverTimestamp(),
                      });

                      if (mounted) {
                        Navigator.pop(dialogContext);
                        Navigator.pushNamed(context, '/pending');
                      }
                    } catch (e) {
                      setDialogState(() => isSubmitting = false);
                    }
                  },
                  child: isSubmitting
                      ? const CircularProgressIndicator()
                      : const Text('Submit'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  Widget _actionCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          color: const Color(0xFF1A3040),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: color.withOpacity(0.3), // ✅ FIXED HERE
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('TransitRestore')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text("Hi, ${user?.email ?? 'User'}"),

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
                    onTap: () {},
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('lost_reports')
                    .where('userId', isEqualTo: user?.uid)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(
                        child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data!.docs;

                  if (docs.isEmpty) {
                    return const Text('No reports yet');
                  }

                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final data = docs[index];

                      return ListTile(
                        title: Text(data['itemDescription']),
                        subtitle: Text(data['status']),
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