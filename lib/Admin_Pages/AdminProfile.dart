import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Adminprofile extends StatelessWidget {
  const Adminprofile({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(
        title: const Text("Admin Profile"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            // ===================== PROFILE =====================
            const CircleAvatar(
              radius: 40,
              backgroundColor: Colors.blue,
              child: Icon(Icons.person, size: 40, color: Colors.white),
            ),

            const SizedBox(height: 15),

            const Text(
              "Admin",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 30),

            // ===================== LOST COUNT =====================
            streamTile(
              icon: Icons.report,
              title: "Total Lost Items",
              stream: FirebaseFirestore.instance
                  .collection('lost_reports')
                  .snapshots(),
            ),

            // ===================== MATCH COUNT =====================
            streamTile(
              icon: Icons.compare,
              title: "Total Matches",
              stream: FirebaseFirestore.instance
                  .collection('lost_reports')
                  .snapshots(),
            ),

            // ===================== DELIVERY COUNT =====================
            streamTile(
              icon: Icons.local_shipping,
              title: "Delivery Requests",
              stream: FirebaseFirestore.instance
                  .collection('deliveries')
                  .snapshots(),
            ),
          ],
        ),
      ),
    );
  }

  // ===================== REAL-TIME TILE =====================
  Widget streamTile({
    required IconData icon,
    required String title,
    required Stream<QuerySnapshot> stream,
  }) {
    return StreamBuilder<QuerySnapshot>(
      stream: stream,
      builder: (context, snapshot) {

        int count = snapshot.data?.docs.length ?? 0;

        return ListTile(
          leading: Icon(icon),
          title: Text(title),
          trailing: Text(count.toString()),
        );
      },
    );
  }
}