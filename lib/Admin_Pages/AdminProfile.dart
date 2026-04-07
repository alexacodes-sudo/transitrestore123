import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../Signin&Resgisters/sign_in.dart';

class Adminprofile extends StatelessWidget {
  const Adminprofile({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F2027),

      appBar: AppBar(
        backgroundColor: const Color(0xFF203A43),
        elevation: 0,
        title: const Text(
          "Admin Dashboard",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ================= HEADER =================
            Row(
              children: [
                const CircleAvatar(
                  radius: 35,
                  backgroundColor: Color(0xFF1E88E5),
                  child: Icon(Icons.admin_panel_settings,
                      color: Colors.white, size: 30),
                ),

                const SizedBox(width: 15),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Admin",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      FirebaseAuth.instance.currentUser?.email ?? "",
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 30),

            // ================= STATS =================
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                children: [

                  statCard(
                    title: "Lost Items",
                    icon: Icons.report,
                    color: Colors.orange,
                    stream: FirebaseFirestore.instance
                        .collection('lost_reports')
                        .snapshots(),
                  ),

                  statCard(
                    title: "Approved Matches",
                    icon: Icons.check_circle,
                    color: Colors.blue,
                    stream: FirebaseFirestore.instance
                        .collection('lost_reports')
                        .where('status', isEqualTo: 'approved')
                        .snapshots(),
                  ),

                  statCard(
                    title: "Deliveries",
                    icon: Icons.local_shipping,
                    color: Colors.green,
                    stream: FirebaseFirestore.instance
                        .collection('delivery_requests')
                        .snapshots(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // ================= LOGOUT =================
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.logout),
                label: const Text("Logout"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () async {
                  await FirebaseAuth.instance.signOut();

                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const SignInPage()),
                        (route) => false,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= STAT CARD =================
  Widget statCard({
    required String title,
    required IconData icon,
    required Color color,
    required Stream<QuerySnapshot> stream,
  }) {
    return StreamBuilder<QuerySnapshot>(
      stream: stream,
      builder: (context, snapshot) {

        int count = snapshot.data?.docs.length ?? 0;

        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1A3040),
            borderRadius: BorderRadius.circular(20),

            // ✅ NO OPACITY HERE
            border: Border.all(color: color),
          ),
          padding: const EdgeInsets.all(15),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              Icon(icon, color: color, size: 30),

              const SizedBox(height: 15),

              Text(
                count.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                title,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}