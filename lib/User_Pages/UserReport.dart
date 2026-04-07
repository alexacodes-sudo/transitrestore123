import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomScreen extends StatefulWidget {
  const HomScreen({super.key});

  @override
  State<HomScreen> createState() => _HomScreenState();
}

class _HomScreenState extends State<HomScreen> {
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
      barrierDismissible: true,
      builder: (dialogContext) {
        bool isSubmitting = false;
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1A3040),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('Report Lost Item',
                  style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
              contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: MediaQuery.of(context).size.width * 0.9,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Bus Route', style: TextStyle(color: Colors.white70, fontSize: 15)),
                      const SizedBox(height: 10),
                      _inputField(controller: _routeController, hint: 'e.g. Vigan – Candon', icon: Icons.route),
                      const SizedBox(height: 20),
                      const Text('Bus Number', style: TextStyle(color: Colors.white70, fontSize: 15)),
                      const SizedBox(height: 10),
                      _inputField(controller: _busNumberController, hint: 'e.g. Bus 42', icon: Icons.directions_bus),
                      const SizedBox(height: 20),
                      const Text('Item Description', style: TextStyle(color: Colors.white70, fontSize: 15)),
                      const SizedBox(height: 10),
                      _inputField(controller: _itemDescController, hint: 'Color, brand, etc.', icon: Icons.description, maxLines: 5),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel', style: TextStyle(color: Colors.white60, fontSize: 16)),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: isSubmitting ? null : () async {
                    if (_routeController.text.isEmpty || _busNumberController.text.isEmpty || _itemDescController.text.isEmpty) return;
                    setDialogState(() => isSubmitting = true);
                    try {
                      await FirebaseFirestore.instance.collection('lost_reports').add({
                        'userId': user?.uid,
                        'userEmail': user?.email,
                        'busRoute': _routeController.text.trim(),
                        'busNumber': _busNumberController.text.trim(),
                        'itemDescription': _itemDescController.text.trim(),
                        'status': 'pending',
                        'createdAt': FieldValue.serverTimestamp(),
                      });
                      if (mounted) {
                        Navigator.pop(dialogContext);
                        Navigator.pushNamed(context, '/pending');
                      }
                    } catch (e) {
                      setDialogState(() => isSubmitting = false);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF424D61),
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
                  ),
                  child: isSubmitting
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Submit', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showRequestDeliveryDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A3040),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Request Delivery', style: TextStyle(color: Colors.white)),
        content: const Text('Available once your item is matched.', style: TextStyle(color: Colors.white60)),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF424D61)),
            child: const Text('Got it', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _inputField({required TextEditingController controller, required String hint, required IconData icon, int maxLines = 1}) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white, fontSize: 16),
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white24, fontSize: 15),
        prefixIcon: Icon(icon, color: const Color(0xFF424D61), size: 22),
        filled: true,
        fillColor: const Color(0xFF0F2027),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F2027),
      appBar: AppBar(
        backgroundColor: const Color(0xFF203A43),
        elevation: 0,
        title: const Text('TransitRestore', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22)),
        actions: [
          IconButton(icon: const Icon(Icons.notifications_none_rounded, color: Colors.white), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Hi, ${user?.email?.split('@')[0] ?? 'User'}!", style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            const Text("What can we do for you today?", style: TextStyle(color: Colors.white54, fontSize: 14)),
            const SizedBox(height: 25),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF1E88E5), Color(0xFF1565C0)]),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.tips_and_updates_rounded, color: Colors.white, size: 30),
                  SizedBox(height: 10),
                  Text('Pro Tip:', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  Text('Always check the bus number on your ticket.', style: TextStyle(color: Colors.white, fontSize: 13)),
                ],
              ),
            ),

            const SizedBox(height: 30),
            Row(
              children: [
                Expanded(child: _actionCard(icon: Icons.add_box_rounded, title: 'New Report', color: const Color(0xFF1E88E5), onTap: _showReportLostItemDialog)),
                const SizedBox(width: 15),
                Expanded(child: _actionCard(icon: Icons.local_shipping_rounded, title: 'Delivery', color: const Color(0xFF8E24AA), onTap: _showRequestDeliveryDialog)),
              ],
            ),

            const SizedBox(height: 30),
            const Text('Recent Report', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('lost_reports').where('userId', isEqualTo: user?.uid).orderBy('createdAt', descending: true).limit(1).snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const SizedBox.shrink();
                var lastReport = snapshot.data!.docs.first;
                return Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A3040),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.inventory_2_rounded, color: Colors.blue),
                    title: Text(lastReport['itemDescription'], style: const TextStyle(color: Colors.white)),
                    subtitle: Text("Status: ${lastReport['status']}", style: const TextStyle(color: Colors.white54)),
                    onTap: () => Navigator.pushNamed(context, '/pending'),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF203A43),
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.white38,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          if (index == 1) Navigator.pushNamed(context, '/pending');
          if (index == 2) Navigator.pushNamed(context, '/profile');
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.grid_view_rounded), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment_rounded), label: 'Reports'),
          BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _actionCard({required IconData icon, required String title, required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 100,
        decoration: BoxDecoration(
            color: const Color(0xFF1A3040),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withValues(alpha: 0.3))
        ),
        child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 13))
            ]
        ),
      ),
    );
  }
}